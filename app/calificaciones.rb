class Calificaciones
  PATRON_CALLBACK = /\Acalificar:(?<id_contenido>[PMS]\d+):(?<puntaje>[1-5])\z/

  def self.procesar(bot, message)
    bot.api.answer_callback_query(callback_query_id: message.id)

    nil unless PATRON_CALLBACK.match?(message.data)
  end
end
