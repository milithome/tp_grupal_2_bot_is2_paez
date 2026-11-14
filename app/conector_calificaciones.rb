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

    procesar_calificacion(response)
  rescue Faraday::Error => e
    raise ErrorConexionApi, e.message
  end

  private

  def procesar_calificacion(response)
    cuerpo = JSON.parse(response.body)

    if response.success?
      return {
        estado: :calificacion_registrada,
        mensaje: validar_mensaje_calificacion!(cuerpo)
      }
    end

    return { estado: :contenido_ya_calificado } if response.status == 400 &&
                                                    cuerpo['error'] == 'Contenido ya fue calificado'

    error_esperado = ERRORES_CALIFICACION[response.status]
    return { estado: error_esperado.to_sym } if error_esperado && cuerpo['error'] == error_esperado

    raise ErrorRespuestaApi, "La API respondio con HTTP #{response.status}"
  rescue JSON::ParserError
    raise ErrorRespuestaApi, 'La API devolvió una respuesta JSON inválida'
  end

  def validar_mensaje_calificacion!(cuerpo)
    mensaje = cuerpo['mensaje']

    unless cuerpo['resultado'] == 'calificacion_registrada' &&
           mensaje.is_a?(String) && !mensaje.strip.empty?
      raise ErrorRespuestaApi, 'La API devolvió una respuesta de calificación inválida'
    end

    mensaje
  end
end
