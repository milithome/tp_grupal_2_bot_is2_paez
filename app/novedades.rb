require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"
require "#{File.dirname(__FILE__)}/lista"

class Novedades
  TEXTO_MENU = 'Novedades de la semana'.freeze
  MENSAJE_ERROR = 'No se pudieron obtener las novedades. Intente nuevamente.'.freeze
  TEXTO_OPCIONES = 'Opciones'.freeze

  ENCABEZADOS = {
    'peliculas' => 'Últimas películas agregadas:',
    'series' => "Últimos capítulos agregados:\n(T: temporada. C: capítulo)",
    'miniseries' => "Últimos capítulos agregados:\n(C: capítulo)"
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

  def self.abrir_opciones(bot, message)
    id_contenido = message.data.delete_prefix('novedad:')

    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: etiqueta(message),
      reply_markup: Lista.teclado(id_contenido)
    )
  end

  def self.etiqueta(message)
    boton = botones_del_mensaje(message).find { |b| b.callback_data == message.data }
    boton&.text || TEXTO_OPCIONES
  end

  def self.botones_del_mensaje(message)
    message.message.reply_markup&.inline_keyboard&.flatten || []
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
        callback_data: "novedad:#{novedad['id_contenido']}"
      )
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones.each_slice(2).to_a)
  end

  def self.descripcion(tipo, novedad)
    titulo = acortar(novedad['titulo'], 35)

    case tipo
    when 'peliculas'
      titulo
    when 'series'
      "#{titulo} (T#{novedad['temporada']}C#{novedad['cap']})"
    else
      "#{titulo} (C#{novedad['cap']})"
    end
  end

  def self.acortar(texto, max)
    texto.length > max ? "#{texto[0, max - 1]}…" : texto
  end

  def self.enviar(bot, message, respuesta)
    params = { chat_id: message.message.chat.id, text: respuesta[:texto] }
    params[:reply_markup] = respuesta[:markup] unless respuesta[:markup].nil?

    bot.api.send_message(**params)
  end

  def self.mostrar_menu(bot, message)
    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: TEXTO_MENU,
      reply_markup: teclado
    )
  end
end
