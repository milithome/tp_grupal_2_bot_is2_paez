require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"

class Calificaciones
  PATRON_CALLBACK = /\Acalificar:(?<id_contenido>[PMS]\d+):(?<puntaje>[1-5])\z/
  MENSAJE_ERROR = 'No se pudo registrar la calificación. Intente nuevamente.'.freeze

  def self.procesar(bot, message)
    bot.api.answer_callback_query(callback_query_id: message.id)
    datos = PATRON_CALLBACK.match(message.data)
    return if datos.nil?

    confirmar(bot, message, calificar(message, datos))
  rescue ErrorConexionApi, ErrorRespuestaApi
    enviar_error(bot, message)
  end

  def self.confirmar(bot, message, resultado)
    if resultado[:estado] == :calificacion_registrada
      bot.api.send_message(chat_id: message.message.chat.id, text: resultado[:mensaje])
      quitar_teclado(bot, message)
    else
      enviar_error(bot, message)
    end
  end

  def self.enviar_error(bot, message)
    bot.api.send_message(chat_id: message.message.chat.id, text: MENSAJE_ERROR)
  end

  def self.calificar(message, datos)
    sistema.calificar_contenido(
      chat_id: message.message.chat.id,
      id_contenido: datos[:id_contenido],
      calificacion: datos[:puntaje].to_i
    )
  end

  def self.sistema
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))
  end

  def self.quitar_teclado(bot, message)
    bot.api.edit_message_reply_markup(
      chat_id: message.message.chat.id,
      message_id: message.message.message_id,
      reply_markup: Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [])
    )
  end
end
