require 'spec_helper'
require 'web_mock'
# Uncomment to use VCR
# require 'vcr_helper'

require "#{File.dirname(__FILE__)}/../app/bot_client"

def when_i_send_text(token, message_text)
  body = { "ok": true, "result": [{ "update_id": 693_981_718,
                                    "message": { "message_id": 11,
                                                 "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                                                 "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                                                 "date": 1_557_782_998, "text": message_text,
                                                 "entities": [{ "offset": 0, "length": 6, "type": 'bot_command' }] } }] }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def when_i_send_keyboard_updates(token, message_text, inline_selection)
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": { "id": '608740940475689651', "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                          "message": {
                            "message_id": 626,
                            "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                            "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                            "date": 1_595_282_006,
                            "text": message_text,
                            "reply_markup": {
                              "inline_keyboard": [
                                [{ "text": 'Jon Snow', "callback_data": '1' }],
                                [{ "text": 'Daenerys Targaryen', "callback_data": '2' }],
                                [{ "text": 'Ned Stark', "callback_data": '3' }]
                              ]
                            }
                          },
                          "chat_instance": '2671782303129352872',
                          "data": inline_selection }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def then_i_get_text(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544', 'text' => message_text }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_get_keyboard_message(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544',
              'reply_markup' => '{"inline_keyboard":[[{"text":"Jon Snow","callback_data":"1"},{"text":"Daenerys Targaryen","callback_data":"2"},{"text":"Ned Stark","callback_data":"3"}]]}',
              'text' => 'Quien se queda con el trono?' }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_get_novedades_menu(token)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999,
                       "text": 'Novedades de la semana' } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => '141733544',
                  'text' => 'Novedades de la semana',
                  'reply_markup' => novedades_menu.to_json })
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_get_novedades_con_leyenda(token, texto:, filas:)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', 'last_name' => 'Gutter', 'username' => 'egutter', 'type' => 'private' },
                       "date": 1_557_782_999,
                       "text": texto } }

  reply_markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(
    inline_keyboard: filas.map do |fila|
      fila.map do |label|
        Telegram::Bot::Types::InlineKeyboardButton.new(text: label, callback_data: 'novedad')
      end
    end
  )

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => '141733544',
                  'text' => texto,
                  'reply_markup' => reply_markup.to_json })
    .to_return(status: 200, body: body.to_json, headers: {})
end

def registro_inicio
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: 'Hola'
      }.to_json,
      headers: {
        'Content-Type' => 'application/json'
      }
    )
    .to_return(
      status: 200,
      body: { estado: 'esperando_email' }.to_json
    )
end

def registro_email
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: 'usuario@gmail.com'
      }.to_json,
      headers: {
        'Content-Type' => 'application/json'
      }
    )
    .to_return(
      status: 200,
      body: { estado: 'esperando_nombre' }.to_json
    )
end

def registro_nombre
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: 'Pepe Alvarez'
      }.to_json,
      headers: {
        'Content-Type' => 'application/json'
      }
    )
    .to_return(
      status: 200,
      body: { estado: 'registro_exitoso' }.to_json
    )
end

def email_ya_registrado
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: 'usuario@gmail.com'
      }.to_json,
      headers: {
        'Content-Type' => 'application/json'
      }
    )
    .to_return(
      status: 400,
      body: { error: 'email_repetido' }.to_json
    )
end

def email_invalido
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: '123abc'
      }.to_json,
      headers: {
        'Content-Type' => 'application/json'
      }
    )
    .to_return(
      status: 400,
      body: { error: 'email_invalido' }.to_json
    )
end

def nombre_invalido
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: ''
      }.to_json,
      headers: {
        'Content-Type' => 'application/json'
      }
    )
    .to_return(
      status: 400,
      body: { error: 'nombre_invalido' }.to_json
    )
end

def novedades_menu
  Telegram::Bot::Types::InlineKeyboardMarkup.new(
    inline_keyboard: [
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Películas', callback_data: 'novedades_peliculas')],
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Series', callback_data: 'novedades_series')],
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Miniseries', callback_data: 'novedades_miniseries')]
    ]
  )
end

describe 'BotClient' do
  around(:each) do |example|
    api_url_original = ENV['API_URL']
    ENV['API_URL'] = 'http://limay-api'

    example.run
  ensure
    ENV['API_URL'] = api_url_original
  end

  let(:app) { BotClient.new(token) }
  let(:api_url) { 'http://limay-api' }
  let(:token) { 'fake_token' }

  def novedades_series
    [
      { 'titulo' => 'House of the Dragon', 'temporada' => '1', 'cap' => '1' },
      { 'titulo' => 'Stranger Things', 'temporada' => '4', 'cap' => '9' }
    ]
  end

  def novedades_miniseries
    [
      { 'titulo' => 'Chernobyl', 'cap' => '1' },
      { 'titulo' => "The Queen's Gambit", 'cap' => '3' }
    ]
  end

  def leyenda_series
    "Últimos capítulos agregados:\n(T: temporada. C: capítulo)"
  end

  def leyenda_miniseries
    "Últimos capítulos agregados:\n(C: capítulo)"
  end

  def ejecutar_paso(texto, respuesta_esperada)
    yield if block_given?
    when_i_send_text(token, texto)
    respuesta = then_i_get_text(token, respuesta_esperada)
    BotClient.new(token).run_once
    expect(respuesta).to have_been_requested.once
  end

  def mensaje_novedades_peliculas
    [
      'Novedades de películas de la semana:',
      '1. Volver al futuro (1985)',
      '2. Volver al futuro II (1989)',
      '3. Volver al futuro III (1990)',
      '4. Cortocircuito (1986)',
      '5. Cortocircuito 2 (1988)'
    ].join("\n")
  end

  def mensaje_novedades_series
    "Novedades de series de la semana:\n1. House of the Dragon - Temporada 1, Capítulo 1"
  end

  def mensaje_novedades_miniseries
    "Novedades de miniseries de la semana:\n1. Chernobyl - Capítulo 1"
  end

  def stub_novedades(tipo, mensaje:, novedades: [])
    stub_request(:get, "#{api_url}/novedades")
      .with(query: { tipo: tipo })
      .to_return(
        status: 200,
        body: {
          tipo: tipo,
          novedades: novedades,
          mensaje: mensaje
        }.to_json
      )
  end

  def stub_novedades_con_error(tipo)
    stub_request(:get, "#{api_url}/novedades")
      .with(query: { tipo: tipo })
      .to_return(status: 500, body: '')
  end

  it 'should get a /version message and respond with current version' do
    token = 'fake_token'

    when_i_send_text(token, '/version')
    then_i_get_text(token, Version.current)

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /say_hi message and respond with Hola Emilio' do
    token = 'fake_token'

    when_i_send_text(token, '/say_hi Emilio')
    then_i_get_text(token, 'Hola, Emilio')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /start message and respond with Hola' do
    token = 'fake_token'

    when_i_send_text(token, '/start')
    then_i_get_text(token, 'Hola, Emilio')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /stop message and respond with Chau' do
    token = 'fake_token'

    when_i_send_text(token, '/stop')
    then_i_get_text(token, 'Chau, egutter')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /tv message and respond with an inline keyboard' do
    token = 'fake_token'
    when_i_send_text(token, '/tv')
    then_i_get_keyboard_message(token, 'Quien se queda con el trono?')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /novedades message and respond with the novedades menu' do
    when_i_send_text(token, '/novedades')
    respuesta = then_i_get_novedades_menu(token)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'should get a "Quien se queda con el trono?" message and respond with' do
    token = 'fake_token'

    when_i_send_keyboard_updates(token, 'Quien se queda con el trono?', '2')
    then_i_get_text(token, 'A mi también me encantan los dragones!')

    app = BotClient.new(token)

    app.run_once
  end

  it 'inicia el registro y muestra la respuesta de la API' do
    registro_inicio
    when_i_send_text(token, 'Hola')
    respuesta = then_i_get_text(token, 'Ingrese el mail para registrarse')

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'registro usuario con mail y nombre completo' do
    ejecutar_paso('Hola', 'Ingrese el mail para registrarse') { registro_inicio }
    ejecutar_paso('usuario@gmail.com', 'Ingrese su nombre completo para registrarse') { registro_email }
    ejecutar_paso('Pepe Alvarez', 'Usuario registrado correctamente') { registro_nombre }
  end

  it 'muestra mensaje de rechazo por email invalido' do
    email_invalido
    when_i_send_text(token, '123abc')
    respuesta = then_i_get_text(token, 'El mail ingresado no es válido. Intente nuevamente')
    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra mensaje de rechazo por email ya registrado' do
    email_ya_registrado
    when_i_send_text(token, 'usuario@gmail.com')
    respuesta = then_i_get_text(token, 'El mail ingresado ya está registrado. Intente nuevamente')
    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra mensaje de rechazo por nombre invalido' do
    nombre_invalido
    when_i_send_text(token, '')
    respuesta = then_i_get_text(token, 'El nombre ingresado no es válido. Intente nuevamente')
    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra las novedades de películas al presionar el botón' do
    stub_novedades('peliculas', mensaje: mensaje_novedades_peliculas)
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_peliculas')
    respuesta = then_i_get_text(token, mensaje_novedades_peliculas)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra las novedades de series al presionar el botón' do
    stub_novedades('series', mensaje: mensaje_novedades_series)
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_series')
    respuesta = then_i_get_text(token, mensaje_novedades_series)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra las novedades de miniseries al presionar el botón' do
    stub_novedades('miniseries', mensaje: mensaje_novedades_miniseries)
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_miniseries')
    respuesta = then_i_get_text(token, mensaje_novedades_miniseries)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra la leyenda de T y C al listar novedades de series' do
    stub_novedades('series', mensaje: mensaje_novedades_series, novedades: novedades_series)
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_series')
    respuesta = then_i_get_novedades_con_leyenda(token, texto: leyenda_series, filas: [['House of the Dragon (T1C1)', 'Stranger Things (T4C9)']])
    app.run_once
    expect(respuesta).to have_been_requested.once
  end

  it 'muestra la leyenda de C al listar novedades de miniseries' do
    stub_novedades('miniseries', mensaje: mensaje_novedades_miniseries, novedades: novedades_miniseries)
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_miniseries')
    respuesta = then_i_get_novedades_con_leyenda(token, texto: leyenda_miniseries, filas: [['Chernobyl (C1)', "The Queen's Gambit (C3)"]])
    app.run_once
    expect(respuesta).to have_been_requested.once
  end

  it 'muestra el mensaje cuando no hay novedades' do
    stub_novedades('peliculas', mensaje: 'No hay novedades semanales de películas.')
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_peliculas')
    respuesta = then_i_get_text(token, 'No hay novedades semanales de películas.')

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra un mensaje de error si falla la API de novedades' do
    stub_novedades_con_error('peliculas')
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_peliculas')
    respuesta = then_i_get_text(token, 'No se pudieron obtener las novedades. Intente nuevamente.')

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra un mensaje de error si el botón no es válido' do
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_desconocidas')
    respuesta = then_i_get_text(token, 'No se pudieron obtener las novedades. Intente nuevamente.')

    app.run_once

    expect(respuesta).to have_been_requested.once
  end
end
