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
  query_id = '608740940475689651'
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": { "id": query_id, "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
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

  then_i_answer_callback_query(token, query_id)
end

def when_i_press_novedad(token, tipo, filas, id_contenido)
  query_id = '608740940475689651'
  keyboard = filas.each_slice(2).map do |fila|
    fila.map { |label, id| { 'text' => label, 'callback_data' => "novedad:#{id}" } }
  end

  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": {
        "id": query_id,
        "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
        "message": {
          "message_id": 626,
          "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
          "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
          "date": 1_595_282_006,
          "text": Novedades::ENCABEZADOS.fetch(tipo),
          "reply_markup": { "inline_keyboard": keyboard }
        },
        "chat_instance": '2671782303129352872',
        "data": "novedad:#{id_contenido}"
      }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })

  then_i_answer_callback_query(token, query_id)
end

def when_i_press_agregar_a_lista(token, id_contenido)
  query_id = '608740940475689651'
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": {
        "id": query_id,
        "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
        "message": {
          "message_id": 13,
          "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
          "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
          "date": 1_595_282_006,
          "text": 'House of the Dragon (T1C1)',
          "reply_markup": Lista.teclado(id_contenido).to_compact_hash
        },
        "chat_instance": '2671782303129352872',
        "data": "lista:agregar:#{id_contenido}"
      }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })

  then_i_answer_callback_query(token, query_id)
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

def when_i_press_recomendacion(token, id_contenido, botones)
  query_id = '608740940475689651'
  keyboard = botones.map do |nombre, id|
    [{ 'text' => nombre, 'callback_data' => "recomendacion:#{id}" }]
  end

  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": {
        "id": query_id,
        "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
        "message": {
          "message_id": 626,
          "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
          "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', 'username' => 'egutter', "type": 'private' },
          "date": 1_595_282_006,
          "text": 'Recomendaciones de peliculas:',
          "reply_markup": { "inline_keyboard": keyboard }
        },
        "chat_instance": '2671782303129352872',
        "data": "recomendacion:#{id_contenido}"
      }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })

  then_i_answer_callback_query(token, query_id)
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

def then_i_get_opciones_lista(token, texto, id_contenido)
  body = { "ok": true,
           "result": { "message_id": 13,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', 'last_name' => 'Gutter', 'username' => 'egutter', 'type' => 'private' },
                       "date": 1_557_782_999,
                       "text": texto } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => '141733544',
                  'text' => texto,
                  'reply_markup' => Lista.teclado(id_contenido).to_json })
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_get_recomendaciones_menu(token)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999,
                       "text": 'Recomendaciones' } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => '141733544',
                  'text' => 'Recomendaciones',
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
    inline_keyboard: filas.each_slice(2).map do |fila|
      fila.map do |label, id_contenido|
        Telegram::Bot::Types::InlineKeyboardButton.new(text: label, callback_data: "novedad:#{id_contenido}")
      end
    end
  )

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => '141733544',
                  'text' => texto,
                  'reply_markup' => reply_markup.to_json })
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_get_recomendaciones_con_leyenda(token, texto:, botones:)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999,
                       "text": texto } }

  reply_markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(
    inline_keyboard: botones.map do |nombre, id_contenido|
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: nombre, callback_data: "recomendacion:#{id_contenido}")]
    end
  )

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => '141733544',
                  'text' => texto,
                  'reply_markup' => reply_markup.to_json })
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_remove_keyboard(token)
  stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
    .with(
      body: { 'chat_id' => '141733544',
              'message_id' => '626',
              'reply_markup' => '{"inline_keyboard":[]}' }
    )
    .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})
end

def then_i_get_bienvenida(token)
  body = {
    ok: true,
    result: {
      message_id: 12,
      from: {
        id: 715_612_264,
        is_bot: true,
        first_name: 'fiuba-memo2-prueba',
        username: 'fiuba_memo2_bot'
      },
      chat: {
        id: 141_733_544,
        first_name: 'Emilio',
        last_name: 'Gutter',
        username: 'egutter',
        type: 'private'
      },
      date: 1_557_782_999,
      text: Bienvenida::TEXTO
    }
  }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: {
        'chat_id' => chat_id.to_s,
        'text' => Bienvenida::TEXTO,
        'reply_markup' => Bienvenida.teclado.to_json
      }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def iniciar_registro
  registro_inicio

  when_i_send_keyboard_updates(
    token,
    Bienvenida::TEXTO,
    'iniciar_registro'
  )

  respuesta = then_i_get_text(token, 'Ingrese el mail para registrarse')

  app.run_once

  expect(respuesta).to have_been_requested.once
end

def registrar_usuario_correctamente
  then_i_get_menu(token)

  ejecutar_paso(
    'usuario@gmail.com',
    'Ingrese su nombre completo para registrarse',
    estado: 'esperando_email'
  ) { registro_email }

  ejecutar_paso(
    'Pepe Alvarez',
    'Usuario registrado correctamente',
    estado: 'esperando_nombre'
  ) { registro_nombre }
end

def registro_inicio
  stub_request(:post, "#{api_url}/registro")
    .with(
      body: {
        chat_id: 141_733_544,
        texto: nil
      }.to_json,
      headers: {
        'Authorization' => 'auth-token-de-prueba',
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
        'Authorization' => 'auth-token-de-prueba',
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
        'Authorization' => 'auth-token-de-prueba',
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
        'Authorization' => 'auth-token-de-prueba',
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
        'Authorization' => 'auth-token-de-prueba',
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
        'Authorization' => 'auth-token-de-prueba',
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

def then_i_get_menu(token)
  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: {
        'chat_id' => 141_733_544,
        'text' => Menu::TEXTO,
        'reply_markup' => Menu.teclado.to_json
      }
    )
    .to_return(
      status: 200,
      body: {
        ok: true,
        result: {
          message_id: 1,
          date: 0,
          chat: { id: 141_733_544, type: 'private' },
          text: Menu::TEXTO
        }
      }.to_json
    )
end

def then_i_answer_callback_query(token, query_id)
  stub_request(:post, "https://api.telegram.org/bot#{token}/answerCallbackQuery")
    .with(body: { 'callback_query_id' => query_id })
    .to_return(status: 200, body: { ok: true, result: true }.to_json)
end

describe 'BotClient' do
  around(:each) do |example|
    api_url_original = ENV['API_URL']
    token_original = ENV['TOKEN']
    ENV['API_URL'] = 'http://limay-api'
    ENV['TOKEN'] = 'auth-token-de-prueba'

    example.run
  ensure
    ENV['API_URL'] = api_url_original
    ENV['TOKEN'] = token_original
  end

  let(:app) { BotClient.new(token) }
  let(:api_url) { 'http://limay-api' }
  let(:token) { 'fake_token' }
  let(:chat_id) { 141_733_544 }

  let(:contenidos_mi_lista) do
    [
      { 'tipo' => 'pelicula', 'titulo' => 'Volver al futuro', 'id_contenido' => 'P1' },
      {
        'tipo' => 'serie',
        'titulo' => 'Breaking Bad',
        'temporada' => '1',
        'capitulo' => '1',
        'id_contenido' => 'S1'
      },
      { 'tipo' => 'miniserie', 'titulo' => 'Chernobyl', 'capitulo' => '1', 'id_contenido' => 'M1' }
    ]
  end

  def novedades_series
    [
      { 'id_contenido' => 'S101', 'titulo' => 'House of the Dragon', 'temporada' => '1', 'cap' => '1' },
      { 'id_contenido' => 'S102', 'titulo' => 'Stranger Things', 'temporada' => '4', 'cap' => '9' }
    ]
  end

  def novedades_miniseries
    [
      { 'id_contenido' => 'M201', 'titulo' => 'Chernobyl', 'cap' => '1' },
      { 'id_contenido' => 'M202', 'titulo' => "The Queen's Gambit", 'cap' => '3' }
    ]
  end

  def leyenda_series
    "Últimos capítulos agregados:\n(T: temporada. C: capítulo)"
  end

  def leyenda_miniseries
    "Últimos capítulos agregados:\n(C: capítulo)"
  end

  def mensaje_eliminado
    'La película Volver al futuro se eliminó correctamente de tu lista.'
  end

  def mensaje_no_en_lista
    'El contenido no se encuentra en la lista.'
  end

  def ejecutar_paso(texto, respuesta_esperada, estado:)
    stub_estado_registro(estado)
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

  def filas_novedades_series
    [['House of the Dragon (T1C1)', 'S101'], ['Stranger Things (T4C9)', 'S102']]
  end

  def filas_novedades_miniseries
    [['Chernobyl (C1)', 'M201'], ["The Queen's Gambit (C3)", 'M202']]
  end

  def pedir_novedades(token, tipo, texto, filas)
    when_i_send_keyboard_updates(token, 'Novedades de la semana', "novedades_#{tipo}")
    then_i_get_novedades_con_leyenda(token, texto: texto, filas: filas)
  end

  def stub_novedades(tipo, mensaje:, novedades: [])
    stub_request(:get, "#{api_url}/novedades")
      .with(query: { tipo: tipo }, headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(
        status: 200,
        body: {
          tipo: tipo,
          novedades: novedades,
          mensaje: mensaje
        }.to_json
      )
  end

  def stub_recomendaciones(contenido, chat_id, likeada, vista_decada, novedosa)
    cuerpo = {
      mas_likeada: { nombre: likeada, id_contenido: 'P002', vista: false },
      mas_vista_decada: { nombre: vista_decada, id_contenido: 'P003', vista: false },
      mas_novedosa: { nombre: novedosa, id_contenido: 'P004', vista: false }
    }

    stub_request(:get, "#{api_url}/recomendaciones/#{contenido}")
      .with(query: { chat_id: chat_id }, headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 200, body: cuerpo.to_json)
  end

  def stub_novedades_con_error(tipo)
    stub_request(:get, "#{api_url}/novedades")
      .with(query: { tipo: tipo }, headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 500, body: '')
  end

  def stub_agregar_a_lista_exitoso(
    id_contenido = 'S101',
    mensaje: 'El capítulo 1 de la temporada 1 de la serie House of the Dragon se agregó correctamente a tu lista.'
  )
    stub_request(:post, "#{api_url}/lista")
      .with(
        body: { chat_id: chat_id, id_contenido: id_contenido }.to_json,
        headers: { 'Authorization' => 'auth-token-de-prueba', 'Content-Type' => 'application/json' }
      )
      .to_return(
        status: 201,
        body: { resultado: 'contenido_agregado', mensaje: mensaje }.to_json
      )
  end

  def stub_agregar_a_lista_duplicado(id_contenido = 'S101')
    stub_request(:post, "#{api_url}/lista")
      .with(
        body: { chat_id: chat_id, id_contenido: id_contenido }.to_json,
        headers: { 'Authorization' => 'auth-token-de-prueba', 'Content-Type' => 'application/json' }
      )
      .to_return(
        status: 409,
        body: {
          resultado: 'contenido_ya_en_lista',
          mensaje: 'El contenido ya se encuentra en la lista.'
        }.to_json
      )
  end

  def stub_agregar_a_lista_con_error
    stub_request(:post, "#{api_url}/lista")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 500, body: '')
  end

  def stub_calificacion_exitosa
    stub_request(:post, "#{api_url}/calificaciones")
      .with(
        body: { chat_id: 141_733_544, id_contenido: 'P1112', calificacion: 4 }.to_json,
        headers: { 'Authorization' => 'auth-token-de-prueba', 'Content-Type' => 'application/json' }
      )
      .to_return(
        status: 201,
        body: { resultado: 'calificacion_registrada',
                mensaje: 'Calificaste con 4/5 la película Matrix.' }.to_json
      )
  end

  def stub_calificacion_rechazada
    stub_request(:post, "#{api_url}/calificaciones")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 400, body: { error: 'calificacion_invalida' }.to_json)
  end

  def ejecutar_mensaje(texto, respuesta_esperada, estado:)
    stub_estado_registro(estado)

    when_i_send_text(token, texto)
    respuesta = then_i_get_text(token, respuesta_esperada)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  def presionar_boton_de_calificacion
    stub_request(:post, "https://api.telegram.org/bot#{token}/answerCallbackQuery")
      .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    when_i_send_keyboard_updates(token, 'Calificar película: Matrix', 'calificar:P1112:4')
    app.run_once
  end

  def stub_estado_registro(estado)
    stub_request(:get, "#{api_url}/usuarios/#{chat_id}/registrado")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(
        status: 200,
        body: { estado: estado }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_con_token_invalido
    stub_request(:get, "#{api_url}/usuarios/#{chat_id}/registrado")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 401, body: { mensaje: 'Token invalido' }.to_json)
  end

  it 'should get a /version message and respond with current version' do
    token = 'fake_token'

    when_i_send_text(token, '/version')
    then_i_get_text(token, Version.current)

    app = BotClient.new(token)

    app.run_once
  end

  it 'muestra la bienvenida al iniciar si el usuario no está registrado' do
    stub_estado_registro('registro_no_iniciado')

    when_i_send_text(token, '/start')
    respuesta = then_i_get_bienvenida(token)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'should get a /novedades message and respond with the novedades menu' do
    when_i_send_text(token, '/novedades')
    respuesta = then_i_get_novedades_menu(token)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'inicia el registro y muestra la respuesta de la API' do
    iniciar_registro
  end

  it 'registro usuario con mail y nombre completo' do
    registrar_usuario_correctamente
  end

  it 'muestra mensaje de rechazo por email invalido' do
    email_invalido

    ejecutar_mensaje('123abc', 'El mail ingresado no es válido. Intente nuevamente', estado: 'esperando_email')
  end

  it 'muestra mensaje de rechazo por email ya registrado' do
    email_ya_registrado

    ejecutar_mensaje('usuario@gmail.com', 'El mail ingresado ya está registrado. Intente nuevamente', estado: 'esperando_email')
  end

  it 'muestra mensaje de rechazo por nombre invalido' do
    nombre_invalido

    ejecutar_mensaje('', 'El nombre ingresado no es válido. Intente nuevamente', estado: 'esperando_nombre')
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
    respuesta = pedir_novedades(token, 'series', leyenda_series, filas_novedades_series)
    app.run_once
    expect(respuesta).to have_been_requested.once
  end

  it 'muestra la leyenda de C al listar novedades de miniseries' do
    stub_novedades('miniseries', mensaje: mensaje_novedades_miniseries, novedades: novedades_miniseries)
    respuesta = pedir_novedades(token, 'miniseries', leyenda_miniseries, filas_novedades_miniseries)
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

  it 'abre las opciones al tocar una novedad' do
    respuesta = then_i_get_opciones_lista(token, 'House of the Dragon (T1C1)', 'S101')
    when_i_press_novedad(token, 'series', filas_novedades_series, 'S101')
    app.run_once

    expect(respuesta).to have_been_requested.once
    expect(a_request(:post, "https://api.telegram.org/bot#{token}/answerCallbackQuery")).to have_been_requested.once
  end

  it 'agrega la novedad a la lista y lo confirma' do
    stub_agregar_a_lista_exitoso
    mensaje = then_i_get_text(token, 'El capítulo 1 de la temporada 1 de la serie House of the Dragon se agregó correctamente a tu lista.')
    when_i_press_agregar_a_lista(token, 'S101')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'avisa cuando el contenido ya estaba en la lista' do
    stub_agregar_a_lista_duplicado
    mensaje = then_i_get_text(token, 'El contenido ya se encuentra en la lista.')
    when_i_press_agregar_a_lista(token, 'S101')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'muestra un mensaje de error si no se puede agregar a la lista' do
    stub_agregar_a_lista_con_error
    mensaje = then_i_get_text(token, Lista::MENSAJE_ERROR)
    when_i_press_agregar_a_lista(token, 'S101')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'muestra un mensaje de error si el botón no es válido' do
    when_i_send_keyboard_updates(token, 'Novedades de la semana', 'novedades_desconocidas')
    respuesta = then_i_get_text(token, 'No se pudieron obtener las novedades. Intente nuevamente.')

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'envía el mensaje de confirmación que devuelve la API al calificar' do
    stub_calificacion_exitosa
    confirmacion = then_i_get_text(token, 'Calificaste con 4/5 la película Matrix.')
    presionar_boton_de_calificacion

    expect(confirmacion).to have_been_requested.once
  end

  it 'muestra el mensaje de error si la API rechaza la calificación' do
    stub_calificacion_rechazada
    error = then_i_get_text(token, 'No se pudo registrar la calificación. Intente nuevamente.')
    presionar_boton_de_calificacion

    expect(error).to have_been_requested.once
  end

  it 'muestra el menú principal al iniciar si el usuario está registrado' do
    stub_estado_registro('registro_exitoso')

    when_i_send_text(token, 'Hola')
    respuesta = then_i_get_menu(token)

    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'muestra el submenú de novedades al seleccionar Novedades' do
    when_i_send_keyboard_updates(token, Menu::TEXTO, 'menu_novedades')
    respuesta = then_i_get_novedades_menu(token)

    app.run_once

    expect(respuesta).to have_been_requested.once
    expect(a_request(:post, "https://api.telegram.org/bot#{token}/answerCallbackQuery")).to have_been_requested.once
  end

  it 'muestra las recomendaciones de peliculas al presionar el botón' do
    stubear_recomendaciones_pelicula

    assert_respuesta_valida(recomendaciones_pelicula_esperada)
  end

  it 'abre las opciones al tocar una recomendación' do
    respuesta = then_i_get_opciones_lista(token, 'Matrix', 'P002')
    when_i_press_recomendacion(token, 'P002', botones_recomendaciones_pelicula)
    app.run_once

    expect(respuesta).to have_been_requested.once
  end

  it 'agrega una recomendación a la lista y lo confirma' do
    stub_agregar_a_lista_exitoso('P002', mensaje: 'La película Matrix se agregó correctamente a tu lista.')
    mensaje = then_i_get_text(token, 'La película Matrix se agregó correctamente a tu lista.')
    when_i_press_agregar_a_lista(token, 'P002')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'muestra un mensaje de error si no se puede agregar la recomendación' do
    stub_agregar_a_lista_con_error
    mensaje = then_i_get_text(token, Lista::MENSAJE_ERROR)
    when_i_press_agregar_a_lista(token, 'P002')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  def recomendaciones_pelicula_esperada
    then_i_get_recomendaciones_con_leyenda(
      token,
      texto: 'Recomendaciones de peliculas:',
      botones: botones_recomendaciones_pelicula
    )
  end

  def botones_recomendaciones_pelicula
    [['Matrix', 'P002'], ['Interstellar', 'P003'], ['Dungeons And Dragons', 'P004']]
  end

  def stubear_recomendaciones_pelicula
    stub_recomendaciones('peliculas', '141733544', 'Matrix', 'Interstellar', 'Dungeons And Dragons')
    when_i_send_keyboard_updates(token, Recomendaciones::TEXTO, 'recomendaciones_peliculas')
  end

  def assert_respuesta_valida(respuesta)
    app.run_once
    expect(respuesta).to have_been_requested.once
    expect(a_request(:post, "https://api.telegram.org/bot#{token}/answerCallbackQuery")).to have_been_requested.once
  end

  def stub_lista(chat_id, contenidos)
    stub_request(:get, "#{api_url}/lista/#{chat_id}")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 200, body: { contenidos: contenidos }.to_json)
  end

  def stub_mensaje_mi_lista(token, contenidos)
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: {
              'chat_id' => chat_id.to_s,
              'text' => MiLista::TEXTO_MENU,
              'reply_markup' => MiLista.teclado(contenidos).to_json
            })
      .to_return(status: 200, body: { ok: true }.to_json)
  end

  def stub_opciones_mi_lista(id_contenido, texto)
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: {
              'chat_id' => chat_id.to_s,
              'text' => texto,
              'reply_markup' => MiLista.teclado_opciones(id_contenido).to_json
            })
      .to_return(status: 200, body: { ok: true }.to_json)
  end

  def when_i_press_contenido_de_mi_lista(id_contenido)
    query_id = '608740940475689651'
    body = {
      "ok": true, "result": [{
        "update_id": 866_033_907,
        "callback_query": {
          "id": query_id,
          "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
          "message": {
            "message_id": 626,
            "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
            "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
            "date": 1_595_282_006,
            "text": MiLista::TEXTO_MENU,
            "reply_markup": MiLista.teclado(contenidos_mi_lista).to_compact_hash
          },
          "chat_instance": '2671782303129352872',
          "data": "mi_lista:contenido:#{id_contenido}"
        }
      }]
    }

    stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
      .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })

    then_i_answer_callback_query(token, query_id)
  end

  it 'muestra los contenidos de Mi Lista' do
    stub_lista(chat_id, contenidos_mi_lista)
    mensaje = stub_mensaje_mi_lista(token, contenidos_mi_lista)
    when_i_send_keyboard_updates(token, Menu::TEXTO, 'menu_mi_lista')
    app.run_once
    expect(mensaje).to have_been_requested
  end

  it 'elimina un contenido de Mi Lista' do
    stub_eliminar_de_lista('P1', 200, 'contenido_eliminado', mensaje_eliminado)
    mensaje = then_i_get_text(token, mensaje_eliminado)
    when_i_send_keyboard_updates(token, MiLista::TEXTO_MENU, 'mi_lista:eliminar:P1')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'avisa cuando el contenido ya no está en Mi Lista' do
    stub_eliminar_de_lista('P1', 404, 'contenido_no_en_lista', mensaje_no_en_lista)
    mensaje = then_i_get_text(token, mensaje_no_en_lista)
    when_i_send_keyboard_updates(token, MiLista::TEXTO_MENU, 'mi_lista:eliminar:P1')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'muestra un mensaje de error si no se puede eliminar' do # rubocop:disable RSpec/ExampleLength
    stub_request(:delete, "#{api_url}/lista/#{chat_id}/P1")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 500, body: '{}')
    mensaje = then_i_get_text(token, MiLista::MENSAJE_ERROR)
    when_i_send_keyboard_updates(token, MiLista::TEXTO_MENU, 'mi_lista:eliminar:P1')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'abre las opciones de un contenido de Mi Lista' do
    mensaje = stub_opciones_mi_lista('P1', 'Volver al futuro')
    when_i_press_contenido_de_mi_lista('P1')
    app.run_once

    expect(mensaje).to have_been_requested.once
  end

  it 'muestra los detalles de un contenido' do
    stub_detalles('P001')
    mensaje = then_i_get_text(token, texto_detalles)
    when_i_send_keyboard_updates(token, 'Detalles', 'detalles:P001')

    assert_respuesta_valida(mensaje)
  end

  it 'muestra un error genérico cuando la API responde 401' do
    stub_request_con_token_invalido

    when_i_send_text(token, '/start')
    mensaje_error = then_i_get_text(token, 'Error al conectar con servidor.')

    app.run_once

    expect(mensaje_error).to have_been_requested.once
  end

  def detalles_de_prueba
    {
      titulo: 'La odisea',
      genero: 'Drama',
      anio: 2026,
      resumen: 'Resumen de prueba en inglés',
      actores: 'Actor Uno, Actriz Dos',
      calificacion: '8.0'
    }
  end

  def texto_detalles
    "Título: La odisea\n" \
      "Género: Drama\n" \
      "Año: 2026\n" \
      "Resumen (en inglés): Resumen de prueba en inglés\n" \
      "Actores: Actor Uno, Actriz Dos\n" \
      'Calificación: 8.0'
  end

  def stub_detalles(id_contenido)
    stub_request(:get, "#{api_url}/contenidos/#{id_contenido}/detalles")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: 200, body: detalles_de_prueba.to_json)
  end

  def stub_eliminar_de_lista(id_contenido, status, resultado, mensaje)
    stub_request(:delete, "#{api_url}/lista/#{chat_id}/#{id_contenido}")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(status: status, body: { resultado: resultado, mensaje: mensaje }.to_json)
  end
end
