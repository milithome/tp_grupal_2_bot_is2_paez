require 'json'

class ConectorDetalles
  def initialize(connection)
    @connection = connection
  end

  def obtener_detalles(id_contenido:)
    response = @connection.get("contenidos/#{id_contenido}/detalles")

    raise ErrorRespuestaApi, "La API respondió con HTTP #{response.status}" unless response.success?

    JSON.parse(response.body)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end
end
