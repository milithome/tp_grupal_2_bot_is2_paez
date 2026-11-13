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
    { estado: :calificacion_registrada, mensaje: cuerpo['mensaje'] }
  end
end
