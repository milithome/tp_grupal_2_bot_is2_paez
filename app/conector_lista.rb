require 'json'

class ConectorLista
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
  end

  private

  def procesar_respuesta(response)
    cuerpo = JSON.parse(response.body)

    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    { estado: :contenido_agregado, mensaje: cuerpo['mensaje'] }
  end
end
