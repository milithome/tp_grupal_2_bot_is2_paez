require 'json'

class ConectorCalificaciones
  def initialize(connection)
    @connection = connection
  end

  def calificar_contenido(chat_id:, id_contenido:, calificacion:)
    response = @connection.post('calificaciones') do |request|
      request.body = {
        chat_id: chat_id,
        id_contenido: id_contenido,
        calificacion: calificacion
      }.to_json
    end

    cuerpo = JSON.parse(response.body)

    return { estado: :calificacion_registrada, mensaje: cuerpo['mensaje'] } if response.success?

    return { estado: :calificacion_invalida } if response.status == 400 && cuerpo['error'] == 'calificacion_invalida'

    return { estado: :contenido_no_existe } if response.status == 404 && cuerpo['error'] == 'contenido_no_existe'

    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}"
  end
end
