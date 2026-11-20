require 'json'

class ConectorLista
  RESULTADOS = {
    'contenido_agregado' => :contenido_agregado,
    'contenido_ya_en_lista' => :contenido_ya_en_lista,
    'contenido_eliminado' => :contenido_eliminado,
    'contenido_no_en_lista' => :contenido_no_en_lista
  }.freeze

  ERROR_CONTENIDO_NO_EXISTE = 'contenido_no_existe'.freeze

  def initialize(connection)
    @connection = connection
  end

  def agregar_a_lista(chat_id:, id_contenido:)
    response = @connection.post('lista') do |request|
      request.body = {
        chat_id: chat_id,
        id_contenido: id_contenido
      }.to_json
    end

    procesar_respuesta(response)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  end

  def eliminar_de_lista(chat_id:, id_contenido:)
    response = @connection.delete("lista/#{chat_id}/#{id_contenido}")

    procesar_eliminacion(response)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  end

  def obtener_contenidos(chat_id:)
    response = @connection.get("lista/#{chat_id}")

    raise ErrorRespuestaApi, "La API respondió con HTTP #{response.status}" unless response.success?

    cuerpo = JSON.parse(response.body)
    validar_contenidos(cuerpo)
    cuerpo['contenidos']
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  private

  def procesar_respuesta(response)
    cuerpo = JSON.parse(response.body)

    return resultado(cuerpo, 'contenido_ya_en_lista') if response.status == 409
    return { estado: :contenido_no_existe } if contenido_inexistente?(response, cuerpo)
    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    resultado(cuerpo, 'contenido_agregado')
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  def procesar_eliminacion(response)
    cuerpo = JSON.parse(response.body)

    return resultado(cuerpo, 'contenido_no_en_lista') if response.status == 404

    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    resultado(cuerpo, 'contenido_eliminado')
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  def resultado(cuerpo, esperado)
    unless cuerpo['resultado'] == esperado &&
           cuerpo['mensaje'].is_a?(String) && !cuerpo['mensaje'].strip.empty?
      raise ErrorRespuestaApi, 'La API devolvió una respuesta de lista inválida'
    end

    { estado: RESULTADOS.fetch(esperado), mensaje: cuerpo['mensaje'] }
  end

  def contenido_inexistente?(response, cuerpo)
    response.status == 404 && cuerpo['error'] == ERROR_CONTENIDO_NO_EXISTE
  end

  def validar_contenidos(cuerpo)
    contenidos = cuerpo['contenidos'] if cuerpo.is_a?(Hash)
    return if contenidos.is_a?(Array) && contenidos.all? { |c| contenido_valido?(c) }

    raise ErrorRespuestaApi, 'La API devolvió una respuesta de lista inválida'
  end

  def contenido_valido?(contenido)
    contenido.is_a?(Hash) && texto_presente?(contenido['id_contenido'])
  end

  def texto_presente?(valor)
    valor.is_a?(String) && !valor.strip.empty?
  end
end
