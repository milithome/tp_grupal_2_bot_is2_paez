require 'spec_helper'
require 'webmock/rspec'
require_relative '../app/conector_api'

describe ConectorApi do
  let(:api_url) { 'http://limay-api' }
  let(:conector) { described_class.new(api_url: api_url) }

  let(:api_registro) do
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

  it 'envía el mensaje del usuario a la API del registro' do
    api_registro
    respuesta = conector.registrar_usuario(chat_id: 141_733_544, texto: 'Hola')

    expect(api_registro).to have_been_requested.once
    expect(respuesta).to eq(:esperando_email)
  end
end
