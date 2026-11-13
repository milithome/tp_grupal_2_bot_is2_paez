require 'json'

class ConectorCalificaciones
  ERRORES_CALIFICACION = {
    400 => 'calificacion_invalida',
    404 => 'contenido_no_existe'
  }.freeze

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

    error_esperado = ERRORES_CALIFICACION[response.status]
    return { estado: error_esperado.to_sym } if error_esperado && cuerpo['error'] == error_esperado

    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}"
  end
end
