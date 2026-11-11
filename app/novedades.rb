require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"

class Novedades
  TEXTO_MENU = 'Novedades de la semana'.freeze
  MENSAJE_ERROR = 'No se pudieron obtener las novedades. Intente nuevamente.'.freeze

  BOTONES = {
    'novedades_peliculas' => 'peliculas',
    'novedades_series' => 'series',
    'novedades_miniseries' => 'miniseries'
  }.freeze

  ETIQUETAS = {
    'peliculas' => 'Películas',
    'series' => 'Series',
    'miniseries' => 'Miniseries'
  }.freeze

  def self.teclado
    kb = BOTONES.map do |callback_data, tipo|
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: ETIQUETAS[tipo], callback_data: callback_data)]
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)
  end

  def self.procesar(bot, message)
    responder(bot, message, mensaje_para(message.data))
  rescue ErrorConexionApi, ErrorRespuestaApi, KeyError
    responder(bot, message, MENSAJE_ERROR)
  end

  def self.mensaje_para(callback_data)
    tipo = BOTONES.fetch(callback_data)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))
    sistema.obtener_novedades(tipo: tipo)[:mensaje]
  end

  def self.responder(bot, message, texto)
    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: texto
    )
  end
end
