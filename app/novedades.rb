require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"

class Novedades
  TEXTO_MENU = 'Novedades de la semana'.freeze
  MENSAJE_ERROR = 'No se pudieron obtener las novedades. Intente nuevamente.'.freeze

  ENCABEZADOS = {
    'peliculas' => 'Últimas películas agregadas:',
    'series' => 'Últimos capítulos agregados:',
    'miniseries' => 'Últimos capítulos agregados:'
  }.freeze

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
    tipo = BOTONES.fetch(message.data)
    enviar(bot, message, respuesta_para(tipo))
  rescue ErrorConexionApi, ErrorRespuestaApi, KeyError
    enviar(bot, message, { texto: MENSAJE_ERROR, markup: nil })
  end

  def self.respuesta_para(tipo)
    resultado = consultar(tipo)
    return { texto: resultado[:mensaje], markup: nil } if resultado[:novedades].empty?

    { texto: ENCABEZADOS.fetch(tipo), markup: teclado_novedades(resultado[:novedades], tipo) }
  end

  def self.consultar(tipo)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))
    sistema.obtener_novedades(tipo: tipo)
  end

  def self.teclado_novedades(novedades, tipo)
    botones = novedades.map do |novedad|
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: descripcion(tipo, novedad),
        callback_data: 'novedad'
      )
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones.each_slice(2).to_a)
  end

  def self.descripcion(tipo, novedad)
    case tipo
    when 'peliculas'
      novedad['titulo']
    when 'series'
      "#{novedad['titulo']} - Temp. #{novedad['temporada']}, Cap. #{novedad['cap']}"
    else
      "#{novedad['titulo']} - Cap. #{novedad['cap']}"
    end
  end

  def self.enviar(bot, message, respuesta)
    params = { chat_id: message.message.chat.id, text: respuesta[:texto] }
    params[:reply_markup] = respuesta[:markup] unless respuesta[:markup].nil?

    bot.api.send_message(**params)
  end
end
