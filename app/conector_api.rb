require 'faraday'
require 'json'
require 'debug'

class ConectorApi
  ESTADOS_REGISTRO = %w[
    esperando_email
    esperando_nombre
    registro_exitoso
  ].freeze

  def initialize(api_url:)
    @connection = Faraday.new(url: api_url) do |faraday|
      faraday.headers['Content-Type'] = 'application/json'
      faraday.headers['Accept'] = 'application/json'
    end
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

  private

  def procesar_respuesta(response)
    return :registro_invalido if response.status == 400

    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    cuerpo = JSON.parse(response.body)
    estado = cuerpo['estado']

    raise ErrorRespuestaApi, "Estado de registro desconocido: #{estado.inspect}" unless ESTADOS_REGISTRO.include?(estado)

    estado.to_sym
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end
end

class ErrorConexionApi < StandardError; end
class ErrorRespuestaApi < StandardError; end
