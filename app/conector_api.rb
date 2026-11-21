require 'faraday'
require 'json'
require 'debug'
require "#{File.dirname(__FILE__)}/conector_calificaciones"
require "#{File.dirname(__FILE__)}/conector_lista"
require "#{File.dirname(__FILE__)}/conector_detalles"
require "#{File.dirname(__FILE__)}/middleware_autenticacion_api"

class ConectorApi # rubocop:disable Metrics/ClassLength
  ESTADOS_REGISTRO = %w[
    registro_no_iniciado
    esperando_email
    esperando_nombre
    registro_exitoso
  ].freeze

  ERRORES_REGISTRO = %w[
    email_invalido
    email_repetido
    nombre_invalido
  ].freeze

  TIPOS_NOVEDADES = %w[
    peliculas
    series
    miniseries
  ].freeze

  def initialize(api_url:)
    @connection = Faraday.new(url: api_url) do |faraday|
      faraday.headers['Content-Type'] = 'application/json'
      faraday.headers['Accept'] = 'application/json'
      faraday.headers['HTTP_AUTH'] = ENV.fetch('TOKEN', '')
      faraday.use MiddlewareAutenticacionApi
    end

    @calificaciones = ConectorCalificaciones.new(@connection)
    @lista = ConectorLista.new(@connection)
    @detalles = ConectorDetalles.new(@connection)
  end

  def registrar_usuario(chat_id:, texto:)
    response = @connection.post('registro') do |request|
      request.body = {
        chat_id: chat_id,
        texto: texto
      }.to_json
    end

    procesar_respuesta(response)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  end

  def obtener_estado_registro(chat_id:)
    response = @connection.get("usuarios/#{chat_id}/registrado")

    raise ErrorRespuestaApi, "La API respondió con HTTP #{response.status}" unless response.success?

    cuerpo = JSON.parse(response.body)
    validar_estado_registro(cuerpo['estado'])
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  def obtener_novedades(tipo:)
    raise ErrorRespuestaApi, "Tipo de novedad desconocido: #{tipo.inspect}" unless TIPOS_NOVEDADES.include?(tipo)

    response = @connection.get('novedades') do |request|
      request.params['tipo'] = tipo
    end

    procesar_novedades(response)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  end

  def calificar_contenido(chat_id:, id_contenido:, calificacion:)
    @calificaciones.calificar_contenido(
      chat_id: chat_id, id_contenido: id_contenido, calificacion: calificacion
    )
  end

  def agregar_a_lista(chat_id:, id_contenido:)
    @lista.agregar_a_lista(chat_id: chat_id, id_contenido: id_contenido)
  end

  def eliminar_de_lista(chat_id:, id_contenido:)
    @lista.eliminar_de_lista(chat_id: chat_id, id_contenido: id_contenido)
  end

  def obtener_recomendaciones(contenido:, chat_id:)
    response = @connection.get("recomendaciones/#{contenido}", chat_id: chat_id)
    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    JSON.parse(response.body)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  end

  def obtener_contenidos(chat_id:)
    @lista.obtener_contenidos(chat_id: chat_id)
  end

  def obtener_detalles(id_contenido:)
    @detalles.obtener_detalles(id_contenido: id_contenido)
  end

  private

  def validar_estado_registro(estado)
    raise ErrorRespuestaApi, "Estado de registro desconocido: #{estado.inspect}" unless ESTADOS_REGISTRO.include?(estado)

    estado.to_sym
  end

  def procesar_novedades(response)
    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    cuerpo = JSON.parse(response.body)
    validar_novedades(cuerpo)

    { tipo: cuerpo['tipo'], novedades: cuerpo['novedades'], mensaje: cuerpo['mensaje'] }
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  def validar_novedades(cuerpo)
    return if cuerpo.is_a?(Hash) &&
              cuerpo['novedades'].is_a?(Array) &&
              cuerpo['mensaje'].is_a?(String)

    raise ErrorRespuestaApi, 'La API devolvió una respuesta de novedades inválida'
  end

  def procesar_respuesta(response)
    cuerpo = JSON.parse(response.body)

    estado = if response.status == 400
               procesar_error(cuerpo['error'])
             elsif response.success?
               procesar_estado(cuerpo['estado'])
             else
               raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}"
             end
    estado.to_sym
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  def procesar_estado(estado)
    raise ErrorRespuestaApi, "Estado de registro desconocido: #{estado.inspect}" unless ESTADOS_REGISTRO.include?(estado)

    estado
  end

  def procesar_error(estado)
    raise ErrorRespuestaApi, "Error de registro desconocido: #{estado.inspect}" unless ERRORES_REGISTRO.include?(estado)

    estado
  end
end

class ErrorConexionApi < StandardError; end
class ErrorRespuestaApi < StandardError; end
class ErrorAutorizacionApi < StandardError; end
