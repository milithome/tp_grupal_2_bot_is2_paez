require 'spec_helper'
require 'web_mock'
require "#{File.dirname(__FILE__)}/../app/bot_client"

describe 'Bot client' do
  let(:token) { 'fake_token' }
  let(:app) { BotClient.new(token) }

  it 'inicia el registro al recibir mensaje' do
    when_i_send_text(token, 'Hola')
    respuesta = then_i_get_text(token, 'Ingrese el mail para registrarse')
    app.run_once
    expect(respuesta).to have_been_requested.once
  end
end
