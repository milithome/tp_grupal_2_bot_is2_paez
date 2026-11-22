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
      nombre_para(cuerpo.fetch('mas_novedosa')),
      ids: ids_recomendaciones(cuerpo)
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

  def eliminar_de_lista(chat_id:, id_contenido:)
    @conector_api.eliminar_de_lista(
      chat_id: chat_id,
      id_contenido: id_contenido
    )
  end

  def obtener_contenidos(chat_id:)
    @conector_api.obtener_contenidos(chat_id: chat_id)
  end

  def obtener_detalles(id_contenido:)
    @conector_api.obtener_detalles(id_contenido: id_contenido)
  end

  private

  def nombre_para(recomendacion)
    return recomendacion.fetch('nombre') unless recomendacion.fetch('vista')

    "#{recomendacion.fetch('nombre')} (Volver a ver)"
  end

  def ids_recomendaciones(cuerpo)
    {
      mas_likeada: id_de(cuerpo, 'mas_likeada'),
      mas_vista_decada: id_de(cuerpo, 'mas_vista_decada'),
      mas_novedosa: id_de(cuerpo, 'mas_novedosa')
    }
  end

  def id_de(cuerpo, clave)
    id = cuerpo.fetch(clave).fetch('id_contenido')
    raise KeyError if id.nil? || id.to_s.strip.empty?

    id
  end
end
