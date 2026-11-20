require 'spec_helper'
require 'webmock/rspec'
require_relative '../app/conector_api'

describe ConectorLista do
  let(:api_url) { 'http://limay-api' }
  let(:connection) { Faraday.new(url: api_url) }
  let(:conector) { described_class.new(connection) }
  let(:chat_id) { 141_733_544 }

  describe '#obtener_contenidos' do
    let(:contenidos) do
      [
        { tipo: 'pelicula', titulo: 'Volver al futuro', id_contenido: 'P1' },
        { tipo: 'serie', titulo: 'Breaking Bad', temporada: 1, capitulo: 1, id_contenido: 'S1' },
        { tipo: 'miniserie', titulo: 'Chernobyl', capitulo: 1, id_contenido: 'M1' }
      ]
    end

    def stub_lista(status: 200, body: { contenidos: [] })
      stub_request(:get, "#{api_url}/lista/#{chat_id}")
        .to_return(status: status, body: body.to_json)
    end

    it 'devuelve los contenidos del usuario' do
      stub = stub_lista(body: { contenidos: contenidos })

      expect(conector.obtener_contenidos(chat_id: chat_id)).to eq(
        contenidos.map { |contenido| contenido.transform_keys(&:to_s) }
      )
      expect(stub).to have_been_requested.once
    end

    it 'devuelve una lista vacía si el usuario no tiene contenidos' do
      stub_lista

      expect(conector.obtener_contenidos(chat_id: chat_id)).to eq([])
    end

    it 'levanta ErrorRespuestaApi si la API responde con un error' do
      stub_lista(status: 500)

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorRespuestaApi, /HTTP 500/)
    end

    it 'levanta ErrorRespuestaApi si el JSON es inválido' do
      stub_request(:get, "#{api_url}/lista/#{chat_id}")
        .to_return(status: 200, body: 'esto no es json')

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorRespuestaApi, /JSON inválida/)
    end

    it 'levanta ErrorRespuestaApi si la respuesta no contiene contenidos' do
      stub_lista(body: { resultado: 'ok' })

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorRespuestaApi, /lista inválida/)
    end

    it 'levanta ErrorRespuestaApi si contenidos no es un array' do
      stub_lista(body: { contenidos: 'contenido inválido' })

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorRespuestaApi, /lista inválida/)
    end

    it 'levanta ErrorConexionApi si falla la conexión' do
      stub_request(:get, "#{api_url}/lista/#{chat_id}")
        .to_raise(Faraday::ConnectionFailed.new('boom'))

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorConexionApi, /boom/)
    end

    it 'levanta ErrorRespuestaApi si un contenido no tiene id_contenido' do
      stub_lista(body: { contenidos: [{ tipo: 'pelicula', titulo: 'Volver al futuro' }] })

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorRespuestaApi, /lista inválida/)
    end

    it 'levanta ErrorRespuestaApi si un contenido tiene id_contenido vacío' do
      stub_lista(body: { contenidos: [{ tipo: 'pelicula', titulo: 'Volver al futuro', id_contenido: ' ' }] })

      expect { conector.obtener_contenidos(chat_id: chat_id) }
        .to raise_error(ErrorRespuestaApi, /lista inválida/)
    end
  end
end
