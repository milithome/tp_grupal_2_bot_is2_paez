require 'telegram/bot'
require_relative './sistema'
require_relative './conector_api'

class MiLista
  TEXTO_MENU = 'Estos son los títulos que guardaste anteriormente.'.freeze
  MENSAJE_LISTA_VACIA = 'No guardaste ningún contenido todavía.'.freeze
  TEXTO_OPCIONES = 'Opciones'.freeze
  TEXTO_BOTON_ELIMINAR = 'Eliminar de mi lista'.freeze
  PREFIJO_CONTENIDO = 'mi_lista:contenido:'.freeze
  PREFIJO_ELIMINAR = 'mi_lista:eliminar:'.freeze
  MENSAJE_ERROR = 'No se pudo eliminar el contenido de tu lista. Intentá nuevamente.'.freeze
  TEXTO_BOTON_DETALLES = 'Detalles'.freeze
  PREFIJO_DETALLES = 'detalles:'.freeze

  def self.procesar(bot, message)
    chat_id = message.message.chat.id
    contenidos = sistema.obtener_contenidos(chat_id: chat_id)

    if contenidos.empty?
      return bot.api.send_message(
        chat_id: chat_id, text: MENSAJE_LISTA_VACIA
      )
    end

    bot.api.send_message(
      chat_id: chat_id,
      text: TEXTO_MENU,
      reply_markup: teclado(contenidos)
    )
  end

  def self.teclado(contenidos)
    botones = contenidos.map do |contenido|
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: texto_contenido(contenido),
        callback_data: "#{PREFIJO_CONTENIDO}#{contenido.fetch('id_contenido')}"
      )
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(
      inline_keyboard: botones.map { |boton| [boton] }
    )
  end

  def self.teclado_opciones(id_contenido)
    boton_eliminar = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: TEXTO_BOTON_ELIMINAR,
      callback_data: "#{PREFIJO_ELIMINAR}#{id_contenido}"
    )

    boton_detalles = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: TEXTO_BOTON_DETALLES,
      callback_data: "#{PREFIJO_DETALLES}#{id_contenido}"
    )

    Telegram::Bot::Types::InlineKeyboardMarkup.new(
      inline_keyboard: [[boton_eliminar, boton_detalles]]
    )
  end

  def self.abrir_opciones(bot, message)
    id_contenido = message.data.delete_prefix(PREFIJO_CONTENIDO)

    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: etiqueta(message),
      reply_markup: teclado_opciones(id_contenido)
    )
  end

  def self.eliminar(bot, message)
    resultado = sistema.eliminar_de_lista(
      chat_id: message.message.chat.id,
      id_contenido: message.data.delete_prefix(PREFIJO_ELIMINAR)
    )

    enviar_mensaje(bot, message, resultado[:mensaje])
  rescue ErrorConexionApi, ErrorRespuestaApi
    enviar_mensaje(bot, message, MENSAJE_ERROR)
  end

  def self.enviar_mensaje(bot, message, texto)
    bot.api.send_message(chat_id: message.message.chat.id, text: texto)
  end

  def self.etiqueta(message)
    boton = botones(message).find { |b| b.callback_data == message.data }
    boton&.text || TEXTO_OPCIONES
  end

  def self.botones(message)
    message.message.reply_markup&.inline_keyboard&.flatten || []
  end

  def self.texto_contenido(contenido)
    case contenido['tipo']
    when 'pelicula'
      contenido['titulo']
    when 'serie'
      "#{contenido['titulo']} (T#{contenido['temporada']}C#{contenido['capitulo']})"
    when 'miniserie'
      "#{contenido['titulo']} (C#{contenido['capitulo']})"
    end
  end

  def self.sistema
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))
  end
end
