require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/tv/series"
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"
require "#{File.dirname(__FILE__)}/novedades"
require "#{File.dirname(__FILE__)}/calificaciones"
require "#{File.dirname(__FILE__)}/menu"

class Routes
  include Routing

  on_message '/start' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{message.from.first_name}")
  end

  on_message_pattern %r{/say_hi (?<name>.*)} do |bot, message, args|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{args['name']}")
  end

  on_message '/stop' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Chau, #{message.from.username}")
  end

  on_message '/time' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "La hora es, #{Time.now}")
  end

  on_message '/tv' do |bot, message|
    kb = [Tv::Series.all.map do |tv_serie|
      Telegram::Bot::Types::InlineKeyboardButton.new(text: tv_serie.name, callback_data: tv_serie.id.to_s)
    end]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(chat_id: message.chat.id, text: 'Quien se queda con el trono?', reply_markup: markup)
  end

  on_message '/busqueda_centro' do |bot, message|
    kb = [[Telegram::Bot::Types::KeyboardButton.new(text: 'Compartime tu ubicacion', request_location: true)]]
    markup = Telegram::Bot::Types::ReplyKeyboardMarkup.new(keyboard: kb)
    bot.api.send_message(chat_id: message.chat.id, text: 'Busqueda por ubicacion', reply_markup: markup)
  end

  on_location_response do |bot, message|
    response = "Ubicacion es Lat:#{message.location.latitude} - Long:#{message.location.longitude}"
    puts response
    bot.api.send_message(chat_id: message.chat.id, text: response)
  end

  on_response_to 'Quien se queda con el trono?' do |bot, message|
    response = Tv::Series.handle_response message.data
    bot.api.send_message(chat_id: message.message.chat.id, text: response)
  end

  on_message '/version' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
  end

  on_message '/novedades' do |bot, message|
    bot.api.send_message(
      chat_id: message.chat.id,
      text: Novedades::TEXTO_MENU,
      reply_markup: Novedades.teclado
    )
  end

  on_callback_data_pattern(/\Anovedades_/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Novedades.procesar(bot, message)
  end

  Novedades::ENCABEZADOS.values.uniq.each do |titulo|
    on_response_to(titulo) do |bot, message|
      bot.api.answer_callback_query(callback_query_id: message.id)
    end
  end

  on_response_to('Últimos capítulos agregados:') do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
  end

  on_callback_data_pattern(/\Acalificar:/) do |bot, message|
    Calificaciones.procesar(bot, message)
  end

  on_callback_data_pattern(/\Amenu_novedades\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    Novedades.mostrar_menu(bot, message)
  end

  on_callback_data_pattern(/\Amenu_(recomendaciones|mi_lista)\z/) do |bot, message|
    bot.api.answer_callback_query(callback_query_id: message.id)
    bot.api.send_message(chat_id: message.message.chat.id, text: 'Esta funcionalidad todavía no está disponible.')
  end

  default do |bot, message|
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))

    if sistema.usuario_registrado?(chat_id: message.chat.id)
      Menu.procesar(bot, message)
    else
      Routes.procesar_registro(bot, message)
    end
  end

  def self.procesar_registro(bot, message)
    sistema = Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL')))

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
