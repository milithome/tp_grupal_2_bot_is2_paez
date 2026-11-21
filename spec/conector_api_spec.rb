require 'spec_helper'
require 'webmock/rspec'
require_relative '../app/conector_api'

describe ConectorApi do
  let(:api_url) { 'http://limay-api' }
  let(:conector) { described_class.new(api_url: api_url, token: 'auth-token-de-prueba') }

  let(:api_registro) do
    stub_request(:post, "#{api_url}/registro")
      .with(
        body: {
          chat_id: 141_733_544,
          texto: 'Hola'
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

  def usuario_registrado
    stub_request(:get, "#{api_url}/usuarios/141733544/registrado")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(
        status: 200,
        body: { estado: 'registro_exitoso' }.to_json
      )
  end

  def usuario_no_registrado
    stub_request(:get, "#{api_url}/usuarios/141733544/registrado")
      .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
      .to_return(
        status: 200,
        body: { estado: 'registro_no_iniciado' }.to_json
      )
  end

  it 'devuelve email_invalido cuando la API recibe formato erróneo de email' do
    email_invalido
    resultado = conector.registrar_usuario(chat_id: 141_733_544, texto: '123abc')
    expect(resultado).to eq(:email_invalido)
    expect(email_invalido).to have_been_requested.once
  end

  it 'devuelve email_repetido cuando la API ya tiene el email' do
    email_ya_registrado
    resultado = conector.registrar_usuario(chat_id: 141_733_544, texto: 'usuario@gmail.com')
    expect(resultado).to eq(:email_repetido)
    expect(email_ya_registrado).to have_been_requested.once
  end

  it 'devuelve nombre_invalido cuando la API recibe nombre vacío' do
    nombre_invalido
    resultado = conector.registrar_usuario(chat_id: 141_733_544, texto: '')
    expect(resultado).to eq(:nombre_invalido)
    expect(nombre_invalido).to have_been_requested.once
  end

  describe '#obtener_novedades' do
    let(:pelicula) do
      {
        'id_contenido' => 'P1111',
        'titulo' => 'Volver al futuro',
        'genero' => 'Ciencia ficción',
        'anio' => 1985,
        'fecha_alta' => '2026-11-06'
      }
    end

    let(:mensaje) do
      "Novedades de películas de la semana:\n1. Volver al futuro (1985)"
    end

    def stub_novedades(tipo:, novedades:, mensaje:)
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

    it 'devuelve las novedades de películas' do
      stub_novedades(tipo: 'peliculas', novedades: [pelicula], mensaje: mensaje)

      resultado = conector.obtener_novedades(tipo: 'peliculas')

      expect(resultado).to eq({ tipo: 'peliculas', novedades: [pelicula], mensaje: mensaje })
    end

    it 'devuelve una lista vacía y el mensaje cuando no hay novedades' do
      mensaje_sin_novedades = 'No hay novedades semanales de series.'
      stub_novedades(tipo: 'series', novedades: [], mensaje: mensaje_sin_novedades)

      resultado = conector.obtener_novedades(tipo: 'series')

      expect(resultado[:novedades]).to eq([])
      expect(resultado[:mensaje]).to eq(mensaje_sin_novedades)
    end

    it 'levanta ErrorRespuestaApi si la API responde con error' do
      stub_request(:get, "#{api_url}/novedades")
        .with(query: { tipo: 'miniseries' }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 500, body: '')

      expect { conector.obtener_novedades(tipo: 'miniseries') }
        .to raise_error(ErrorRespuestaApi, /HTTP 500/)
    end

    it 'levanta ErrorRespuestaApi si la respuesta no tiene el formato esperado' do
      stub_novedades(tipo: 'peliculas', novedades: 'no-es-un-array', mensaje: 'mensaje')

      expect { conector.obtener_novedades(tipo: 'peliculas') }
        .to raise_error(ErrorRespuestaApi, /novedades inválida/)
    end

    it 'levanta ErrorRespuestaApi si el JSON es inválido' do
      stub_request(:get, "#{api_url}/novedades")
        .with(query: { tipo: 'peliculas' }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 200, body: 'esto no es json')

      expect { conector.obtener_novedades(tipo: 'peliculas') }
        .to raise_error(ErrorRespuestaApi, /JSON inválida/)
    end

    it 'levanta ErrorRespuestaApi si el tipo no es válido' do
      expect { conector.obtener_novedades(tipo: 'libros') }
        .to raise_error(ErrorRespuestaApi, /Tipo de novedad desconocido/)
    end

    it 'levanta ErrorConexionApi si falla la conexión' do
      stub_request(:get, "#{api_url}/novedades")
        .with(query: { tipo: 'peliculas' }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_raise(Faraday::ConnectionFailed.new('boom'))

      expect { conector.obtener_novedades(tipo: 'peliculas') }
        .to raise_error(ErrorConexionApi, /boom/)
    end
  end

  describe '#obtener_recomendaciones' do
    def recomendaciones
      {
        'mas_likeada' => { 'nombre' => 'Chernobyl', 'vista' => false },
        'mas_vista_decada' => { 'nombre' => 'Devs', 'vista' => false },
        'mas_novedosa' => { 'nombre' => 'Vision Quest', 'vista' => false }
      }
    end

    def stub_recomendaciones
      stub_request(:get, "#{api_url}/recomendaciones/series")
        .with(query: { chat_id: 141_733_544 }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 200, body: recomendaciones.to_json)
    end

    def stub_recomendaciones_con_error
      stub_request(:get, "#{api_url}/recomendaciones/series")
        .with(query: { chat_id: 141_733_544 }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 500, body: '')
    end

    it 'devuelve las recomendaciones que informa la API' do
      stub = stub_recomendaciones

      expect(conector.obtener_recomendaciones(contenido: 'series', chat_id: 141_733_544)).to eq(recomendaciones)
      expect(stub).to have_been_requested.once
    end

    it 'levanta ErrorRespuestaApi si la API responde 500' do
      stub_recomendaciones_con_error

      expect { conector.obtener_recomendaciones(contenido: 'series', chat_id: 141_733_544) }
        .to raise_error(ErrorRespuestaApi, /HTTP 500/)
    end

    it 'levanta ErrorConexionApi si falla la conexión' do
      stub_request(:get, "#{api_url}/recomendaciones/series")
        .with(query: { chat_id: 141_733_544 }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_raise(Faraday::ConnectionFailed.new('boom'))

      expect { conector.obtener_recomendaciones(contenido: 'series', chat_id: 141_733_544) }
        .to raise_error(ErrorConexionApi, /boom/)
    end
  end

  describe 'respuestas 401' do
    def stub_no_autorizado
      stub_request(:get, "#{api_url}/recomendaciones/series")
        .with(query: { chat_id: 141_733_544 }, headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 401, body: { mensaje: 'Token invalido' }.to_json)
    end

    it 'levanta ErrorAutorizacionApi cuando un endpoint directo responde 401' do
      stub_no_autorizado

      expect { conector.obtener_recomendaciones(contenido: 'series', chat_id: 141_733_544) }
        .to raise_error(ErrorAutorizacionApi, /Token invalido/)
    end
  end

  describe '#obtener_estado_registro' do
    it 'devuelve registro_exitoso cuando la API informa que el usuario esta registrado' do
      usuario_registrado

      expect(conector.obtener_estado_registro(chat_id: 141_733_544)).to eq(:registro_exitoso)
    end

    it 'devuelve registro_no_iniciado cuando la API informa que el usuario no esta registrado' do
      usuario_no_registrado

      expect(conector.obtener_estado_registro(chat_id: 141_733_544)).to eq(:registro_no_iniciado)
    end
  end

  describe '#calificar_contenido' do
    let(:mensaje) { 'Calificaste con 4/5 la película Matrix.' }

    def chat_id
      141_733_544
    end

    def id_contenido
      'P001'
    end

    def calificacion
      4
    end

    def stub_calificacion(status:, body:)
      stub_request(:post, "#{api_url}/calificaciones")
        .with(
          body: {
            chat_id: chat_id,
            id_contenido: id_contenido,
            calificacion: calificacion
          }.to_json,
          headers: { 'Authorization' => 'auth-token-de-prueba', 'Content-Type' => 'application/json' }
        )
        .to_return(status: status, body: body.to_json)
    end

    def stub_calificacion_exitosa(confirmacion)
      stub_calificacion(
        status: 201,
        body: { resultado: 'calificacion_registrada', mensaje: confirmacion }
      )
    end

    def calificar
      conector.calificar_contenido(
        chat_id: chat_id,
        id_contenido: id_contenido,
        calificacion: calificacion
      )
    end

    it 'devuelve el estado y el mensaje cuando la API registra la calificación' do
      stub_calificacion_exitosa(mensaje)

      expect(calificar).to eq(estado: :calificacion_registrada, mensaje: mensaje)
    end

    it 'levanta ErrorRespuestaApi si la API responde con un error inesperado' do
      stub_calificacion(status: 500, body: {})

      expect { calificar }.to raise_error(ErrorRespuestaApi, /HTTP 500/)
    end

    it 'devuelve calificacion_invalida cuando la API rechaza el puntaje' do
      stub_calificacion(status: 400, body: { error: 'calificacion_invalida' })

      expect(calificar).to eq(estado: :calificacion_invalida)
    end

    it 'devuelve contenido_no_existe cuando el contenido no existe' do
      stub_calificacion(status: 404, body: { error: 'contenido_no_existe' })

      expect(calificar).to eq(estado: :contenido_no_existe)
    end

    it 'levanta ErrorRespuestaApi si la respuesta exitosa no trae mensaje' do
      stub_calificacion(status: 201, body: { resultado: 'calificacion_registrada' })

      expect { calificar }.to raise_error(ErrorRespuestaApi, /calificación inválida/)
    end

    it 'levanta ErrorRespuestaApi si el JSON es inválido' do
      stub_request(:post, "#{api_url}/calificaciones")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 201, body: 'esto no es json')

      expect { calificar }.to raise_error(ErrorRespuestaApi, /JSON inválida/)
    end

    it 'levanta ErrorConexionApi si falla la conexión' do
      stub_request(:post, "#{api_url}/calificaciones")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_raise(Faraday::ConnectionFailed.new('boom'))

      expect { calificar }.to raise_error(ErrorConexionApi, /boom/)
    end
  end

  describe '#agregar_a_lista' do
    let(:mensaje) { 'La película Matrix se agregó correctamente a tu lista.' }

    let(:mensaje_duplicado) { 'El contenido ya se encuentra en la lista.' }

    def stub_lista_duplicada
      stub_agregar_a_lista(
        status: 409,
        body: { resultado: 'contenido_ya_en_lista', mensaje: mensaje_duplicado }
      )
    end

    def chat_id
      141_733_544
    end

    def id_contenido
      'P001'
    end

    def stub_agregar_a_lista(status:, body:)
      stub_request(:post, "#{api_url}/lista")
        .with(
          body: {
            chat_id: chat_id,
            id_contenido: id_contenido
          }.to_json,
          headers: { 'Authorization' => 'auth-token-de-prueba', 'Content-Type' => 'application/json' }
        )
        .to_return(status: status, body: body.to_json)
    end

    def agregar_a_lista
      conector.agregar_a_lista(chat_id: chat_id, id_contenido: id_contenido)
    end

    it 'devuelve el estado y el mensaje cuando la API agrega el contenido' do
      stub_agregar_a_lista(
        status: 201,
        body: { resultado: 'contenido_agregado', mensaje: mensaje }
      )

      expect(agregar_a_lista).to eq(estado: :contenido_agregado, mensaje: mensaje)
    end

    it 'levanta ErrorRespuestaApi si la API responde con un error inesperado' do
      stub_agregar_a_lista(status: 500, body: {})

      expect { agregar_a_lista }.to raise_error(ErrorRespuestaApi, /HTTP 500/)
    end

    it 'devuelve el estado y el mensaje cuando el contenido ya está en la lista' do
      stub_lista_duplicada

      expect(agregar_a_lista).to eq(estado: :contenido_ya_en_lista, mensaje: mensaje_duplicado)
    end

    it 'devuelve contenido_no_existe cuando el contenido no existe' do
      stub_agregar_a_lista(status: 404, body: { error: 'contenido_no_existe' })

      expect(agregar_a_lista).to eq(estado: :contenido_no_existe)
    end

    it 'levanta ErrorRespuestaApi si la respuesta exitosa no trae mensaje' do
      stub_agregar_a_lista(status: 201, body: { resultado: 'contenido_agregado' })

      expect { agregar_a_lista }.to raise_error(ErrorRespuestaApi, /lista inválida/)
    end

    it 'levanta ErrorRespuestaApi si el JSON es inválido' do
      stub_request(:post, "#{api_url}/lista")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 201, body: 'esto no es json')

      expect { agregar_a_lista }.to raise_error(ErrorRespuestaApi, /JSON inválida/)
    end

    it 'levanta ErrorConexionApi si falla la conexión' do
      stub_request(:post, "#{api_url}/lista")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_raise(Faraday::ConnectionFailed.new('boom'))

      expect { agregar_a_lista }.to raise_error(ErrorConexionApi, /boom/)
    end
  end

  describe '#eliminar_de_lista' do
    let(:mensaje) { 'La película Volver al futuro se eliminó correctamente de tu lista.' }
    let(:mensaje_no_en_lista) { 'El contenido no se encuentra en la lista.' }

    def chat_id
      141_733_544
    end

    def id_contenido
      'P001'
    end

    def stub_eliminar(status:, body:)
      stub_request(:delete, "#{api_url}/lista/#{chat_id}/#{id_contenido}")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: status, body: body.to_json)
    end

    def eliminar
      conector.eliminar_de_lista(chat_id: chat_id, id_contenido: id_contenido)
    end

    it 'devuelve el estado y el mensaje cuando la API elimina el contenido' do
      stub_eliminar(
        status: 200,
        body: { resultado: 'contenido_eliminado', mensaje: mensaje }
      )

      expect(eliminar).to eq(estado: :contenido_eliminado, mensaje: mensaje)
    end

    it 'devuelve el estado y el mensaje cuando el contenido no está en la lista' do
      stub_eliminar(
        status: 404,
        body: { resultado: 'contenido_no_en_lista', mensaje: mensaje_no_en_lista }
      )

      expect(eliminar).to eq(estado: :contenido_no_en_lista, mensaje: mensaje_no_en_lista)
    end

    it 'levanta ErrorRespuestaApi si la API responde con un error inesperado' do
      stub_eliminar(status: 500, body: {})

      expect { eliminar }.to raise_error(ErrorRespuestaApi, /HTTP 500/)
    end

    it 'levanta ErrorRespuestaApi si la respuesta no trae mensaje' do
      stub_eliminar(status: 200, body: { resultado: 'contenido_eliminado' })

      expect { eliminar }.to raise_error(ErrorRespuestaApi, /lista inválida/)
    end

    it 'levanta ErrorRespuestaApi si el JSON es inválido' do
      stub_request(:delete, "#{api_url}/lista/#{chat_id}/#{id_contenido}")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 200, body: 'esto no es json')

      expect { eliminar }.to raise_error(ErrorRespuestaApi, /JSON inválida/)
    end

    it 'levanta ErrorConexionApi si falla la conexión' do
      stub_request(:delete, "#{api_url}/lista/#{chat_id}/#{id_contenido}")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_raise(Faraday::ConnectionFailed.new('boom'))

      expect { eliminar }.to raise_error(ErrorConexionApi, /boom/)
    end
  end

  describe '#obtener_detalles' do
    let(:id_contenido) { 'P001' }

    let(:detalles_esperados) do
      {
        'titulo' => 'La odisea',
        'genero' => 'Drama',
        'anio' => 2026,
        'resumen' => 'Resumen de prueba en inglés',
        'actores' => 'Actor Uno, Actriz Dos',
        'calificacion' => '8.0'
      }
    end

    it 'obtiene los detalles mediante el conector de detalles' do
      stub_request(:get, "#{api_url}/contenidos/#{id_contenido}/detalles")
        .with(headers: { 'Authorization' => 'auth-token-de-prueba' })
        .to_return(status: 200, body: detalles_esperados.to_json)

      expect(conector.obtener_detalles(id_contenido: id_contenido)).to eq(detalles_esperados)
    end
  end
end
