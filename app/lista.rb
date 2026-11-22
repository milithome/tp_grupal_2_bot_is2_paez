require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"

class Lista
  PATRON_CALLBACK = /\Alista:agregar:(?<id_contenido>[PMS]\d+)\z/
  TEXTO_BOTON = 'Agregar a mi lista'.freeze
  MENSAJE_ERROR = 'No se pudo agregar el contenido a tu lista. Intentá nuevamente.'.freeze
  TEXTO_OPCIONES = 'Opciones'.freeze
  TEXTO_BOTON_DETALLES = 'Detalles'.freeze
  PREFIJO_DETALLES = 'detalles:'.freeze

  def self.teclado(id_contenido)
    boton_agregar = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: TEXTO_BOTON,
      callback_data: "lista:agregar:#{id_contenido}"
    )

    boton_detalles = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: TEXTO_BOTON_DETALLES,
      callback_data: "#{PREFIJO_DETALLES}#{id_contenido}"
    )

    Telegram::Bot::Types::InlineKeyboardMarkup.new(
      inline_keyboard: [[boton_agregar, boton_detalles]]
    )
  end

  def self.procesar(bot, message)
    responder_callback(bot, message.id)
    datos = PATRON_CALLBACK.match(message.data)
    return if datos.nil?

    confirmar(bot, message, agregar(message, datos))
  rescue ErrorConexionApi, ErrorRespuestaApi
    enviar_error(bot, message)
  end

  def self.confirmar(bot, message, resultado)
    case resultado[:estado]
    when :contenido_agregado, :contenido_ya_en_lista
      bot.api.send_message(
        chat_id: message.message.chat.id,
        text: resultado[:mensaje]
      )
    when :contenido_no_existe
      enviar_error(bot, message)
    end
  end

  def self.agregar(message, datos)
    sistema.agregar_a_lista(
      chat_id: message.message.chat.id,
      id_contenido: datos[:id_contenido]
    )
  end

  def self.abrir_opciones(bot, message, prefijo:)
    id_contenido = message.data.delete_prefix(prefijo)

    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: etiqueta(message),
      reply_markup: teclado(id_contenido)
    )
  end

  def self.etiqueta(message)
    boton = botones(message).find { |b| b.callback_data == message.data }
    boton&.text || TEXTO_OPCIONES
  end

  def self.botones(message)
    message.message.reply_markup&.inline_keyboard&.flatten || []
  end

  def self.sistema
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))
  end

  def self.enviar_error(bot, message)
    bot.api.send_message(chat_id: message.message.chat.id, text: MENSAJE_ERROR)
  end

  def self.responder_callback(bot, callback_query_id)
    bot.api.answer_callback_query(callback_query_id: callback_query_id)
  rescue Telegram::Bot::Exceptions::ResponseError
    nil
  end
end
