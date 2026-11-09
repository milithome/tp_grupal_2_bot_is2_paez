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
end
