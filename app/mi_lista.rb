require 'telegram/bot'
require_relative './sistema'
require_relative './conector_api'

class MiLista
  TEXTO_MENU = 'Estos son los títulos que guardaste anteriormente.'.freeze
  MENSAJE_LISTA_VACIA = 'No guardaste ningún contenido todavía.'.freeze

  def self.procesar(bot, message)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))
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
        callback_data: "mi_lista_sin_accion:#{contenido.fetch('id_contenido')}"
      )
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(
      inline_keyboard: botones.map { |boton| [boton] }
    )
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
end
