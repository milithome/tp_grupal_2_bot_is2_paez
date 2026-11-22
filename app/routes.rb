require 'faraday'
require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/tv/series"
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"
require "#{File.dirname(__FILE__)}/novedades"
require "#{File.dirname(__FILE__)}/calificaciones"
require "#{File.dirname(__FILE__)}/menu"
require "#{File.dirname(__FILE__)}/bienvenida"
require "#{File.dirname(__FILE__)}/recomendaciones"
require "#{File.dirname(__FILE__)}/lista"
require "#{File.dirname(__FILE__)}/mi_lista"
require "#{File.dirname(__FILE__)}/detalles"

MENSAJE_ERROR_API = 'No pude comunicarme con el servicio. Intentá nuevamente en unos instantes.'.freeze

class Routes # rubocop:disable Metrics/ClassLength
  include Routing

  on_message('/start') { |bot, message| Routes.procesar_inicio(bot, message) }

  on_callback_data_pattern(/\Ainiciar_registro\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))

    resultado = sistema.registrar_usuario(chat_id: message.message.chat.id, texto: nil)

    bot.api.send_message(chat_id: message.message.chat.id, text: mensaje_registro(resultado))
  end

  on_message '/version' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  end

  on_message '/toapi' do |bot, message|
    Faraday.get('http://localhost:3000/version', {}, { 'cid' => Thread.current[:cid] })
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  rescue StandardError => e
    bot.logger.error(e.message)
  end

  on_message '/novedades' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Novedades::TEXTO_MENU, reply_markup: Novedades.teclado)
  end

  on_callback_data_pattern(/\Anovedades_/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Novedades.procesar(bot, message)
  end

  on_callback_data_pattern(/\Anovedad:/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Novedades.abrir_opciones(bot, message)
  end

  on_callback_data_pattern(/\Acalificar:/) do |bot, message|
    Calificaciones.procesar(bot, message)
  end

  on_callback_data_pattern(/\Amenu_novedades\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Novedades.mostrar_menu(bot, message)
  end

  on_callback_data_pattern(/\Alista:agregar:/) do |bot, message|
    Lista.procesar(bot, message)
  end

  on_callback_data_pattern(/\Adetalles:[PMS]\d+\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Detalles.mostrar(bot, message)
  rescue ErrorConexionApi, ErrorRespuestaApi
    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: MENSAJE_ERROR_API
    )
  end

  on_callback_data_pattern(/\Amenu_(mi_lista)\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    MiLista.procesar(bot, message)
  rescue ErrorConexionApi, ErrorRespuestaApi
    bot.api.send_message(chat_id: message.message.chat.id, text: MENSAJE_ERROR_API)
  end

  on_callback_data_pattern(/\Ami_lista:contenido:[PMS]\d+\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    MiLista.abrir_opciones(bot, message)
  end

  on_callback_data_pattern(/\Ami_lista:eliminar:[PMS]\d+\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    MiLista.eliminar(bot, message)
  end

  on_callback_data_pattern(/\Amenu_(recomendaciones)\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Recomendaciones.mostrar_menu(bot, message)
  end

  on_callback_data_pattern(/\Arecomendaciones_/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Recomendaciones.procesar(bot, message)
  end

  on_callback_data_pattern(/\Arecomendacion:/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Recomendaciones.abrir_opciones(bot, message)
  end

  default { |bot, message| procesar_inicio(bot, message) }

  def self.procesar_inicio(bot, message)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))
    estado = sistema.obtener_estado_registro(chat_id: message.chat.id)

    case estado
    when :registro_no_iniciado
      Bienvenida.procesar(bot, message)
    when :esperando_email, :esperando_nombre
      procesar_registro(bot, message)
    when :registro_exitoso
      Menu.procesar(bot, message)
    end
  rescue ErrorConexionApi, ErrorRespuestaApi
    bot.api.send_message(chat_id: message.chat.id, text: MENSAJE_ERROR_API)
  end

  def self.procesar_registro(bot, message)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))

    resultado = sistema.registrar_usuario(chat_id: message.chat.id, texto: message.text)

    bot.api.send_message(chat_id: message.chat.id, text: mensaje_registro(resultado))
    Menu.procesar(bot, message) if resultado == :registro_exitoso
  end

  def self.mensaje_registro(resultado)
    case resultado
    when :esperando_email
      'Ingrese el mail para registrarse'
    when :esperando_nombre
      'Ingrese su nombre completo para registrarse'
    when :registro_exitoso
      'Usuario registrado correctamente'
    when :email_invalido
      'El mail ingresado no es válido. Intente nuevamente'
    when :email_repetido
      'El mail ingresado ya está registrado. Intente nuevamente'
    when :nombre_invalido
      'El nombre ingresado no es válido. Intente nuevamente'
    else
      'No pude procesar su solicitud. Intente nuevamente.'
    end
  end
end
