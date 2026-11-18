require_relative 'recomendaciones_por_gusto'

class Sistema
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar_usuario(chat_id:, texto:)
    @conector_api.registrar_usuario(
      chat_id: chat_id,
      texto: texto
    )
  end

  def obtener_novedades(tipo:)
    @conector_api.obtener_novedades(tipo: tipo)
  end

  def obtener_recomendaciones(contenido:, chat_id:)
    cuerpo = @conector_api.obtener_recomendaciones(contenido: contenido, chat_id: chat_id)

    RecomendacionesPorGusto.new(
      nombre_para(cuerpo.fetch('mas_likeada')),
      nombre_para(cuerpo.fetch('mas_vista_decada')),
      nombre_para(cuerpo.fetch('mas_novedosa'))
    )
  rescue JSON::ParserError, KeyError, RecomendacionInvalida
    raise ErrorRespuestaApi, 'La API devolvió recomendaciones inválidas'
  end

  def obtener_estado_registro(chat_id:)
    @conector_api.obtener_estado_registro(chat_id: chat_id)
  end

  def calificar_contenido(chat_id:, id_contenido:, calificacion:)
    @conector_api.calificar_contenido(
      chat_id: chat_id,
      id_contenido: id_contenido,
      calificacion: calificacion
    )
  end

  def agregar_a_lista(chat_id:, id_contenido:)
    @conector_api.agregar_a_lista(
      chat_id: chat_id,
      id_contenido: id_contenido
    )
  end

  private

  def nombre_para(recomendacion)
    return recomendacion.fetch('nombre') unless recomendacion.fetch('vista')

    "#{recomendacion.fetch('nombre')} (Volver a ver)"
  end
end
