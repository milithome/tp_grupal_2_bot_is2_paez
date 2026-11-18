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

    return { estado: :contenido_ya_en_lista, mensaje: cuerpo['mensaje'] } if response.status == 409
    return { estado: :contenido_no_existe } if contenido_inexistente?(response, cuerpo)
    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}" unless response.success?

    { estado: :contenido_agregado, mensaje: cuerpo['mensaje'] }
  end

  def contenido_inexistente?(response, cuerpo)
    response.status == 404 && cuerpo['error'] == 'contenido_no_existe'
  end
end
