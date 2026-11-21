require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"
require "#{File.dirname(__FILE__)}/lista"

class Recomendaciones
  TEXTO = 'Elija que tipo de recomendaciones quiere ver'.freeze
  MENSAJE_ERROR = 'No se pudieron obtener las recomendaciones. Intente nuevamente.'.freeze

  BOTONES = {
    'recomendaciones_peliculas' => 'Películas',
    'recomendaciones_series' => 'Series',
    'recomendaciones_miniseries' => 'Miniseries'
  }.freeze

  CONTENIDOS = {
    'recomendaciones_peliculas' => 'peliculas',
    'recomendaciones_series' => 'series',
    'recomendaciones_miniseries' => 'miniseries'
  }.freeze

  CLAVES_RECOMENDACIONES = %w[mas_likeada mas_vista_decada mas_novedosa].freeze

  def self.teclado
    kb = BOTONES.map do |callback_data, tipo|
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: tipo, callback_data: callback_data)]
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)
  end

  def self.mostrar_menu(bot, message)
    bot.api.send_message(chat_id: message.message.chat.id, text: TEXTO, reply_markup: teclado)
  end

  def self.procesar(bot, message)
    contenido = CONTENIDOS.fetch(message.data)
    recomendaciones = obtener_recomendaciones(contenido, chat_id: message.message.chat.id)
    enviar(bot, message, contenido, recomendaciones)
  rescue ErrorConexionApi, ErrorRespuestaApi, KeyError
    bot.api.send_message(chat_id: message.message.chat.id, text: MENSAJE_ERROR)
  end

  def self.enviar(bot, message, contenido, recomendaciones)
    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: "Recomendaciones de #{contenido}:",
      reply_markup: teclado_recomendaciones(recomendaciones)
    )
  end

  def self.obtener_recomendaciones(contenido, chat_id:)
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))
           .obtener_recomendaciones(contenido: contenido, chat_id: chat_id)
  end

  def self.teclado_recomendaciones(recomendaciones)
    filas = CLAVES_RECOMENDACIONES.map do |clave|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: recomendaciones.public_send(clave),
        callback_data: "recomendacion:#{recomendaciones.id_contenido(clave)}"
      )]
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: filas)
  end

  def self.abrir_opciones(bot, message)
    Lista.abrir_opciones(bot, message, prefijo: 'recomendacion:')
  end
end
