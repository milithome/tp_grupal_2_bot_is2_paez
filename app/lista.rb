require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"

class Lista
  PATRON_CALLBACK = /\Alista:agregar:(?<id_contenido>[PMS]\d+)\z/
  TEXTO_BOTON = 'Agregar a mi lista'.freeze

  def self.teclado(id_contenido)
    boton = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: TEXTO_BOTON,
      callback_data: "lista:agregar:#{id_contenido}"
    )

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [[boton]])
  end

  def self.procesar(bot, message)
    responder_callback(bot, message.id)
    datos = PATRON_CALLBACK.match(message.data)
    return if datos.nil?

    confirmar(bot, message, agregar(message, datos))
  end

  def self.confirmar(bot, message, resultado)
    return unless resultado[:estado] == :contenido_ya_en_lista

    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: resultado[:mensaje]
    )
  end

  def self.agregar(message, datos)
    sistema.agregar_a_lista(
      chat_id: message.message.chat.id,
      id_contenido: datos[:id_contenido]
    )
  end

  def self.sistema
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))
  end

  def self.responder_callback(bot, callback_query_id)
    bot.api.answer_callback_query(callback_query_id: callback_query_id)
  rescue Telegram::Bot::Exceptions::ResponseError
    nil
  end
end
