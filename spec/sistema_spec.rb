require 'spec_helper'
require_relative '../app/conector_api'
require_relative '../app/sistema'

describe Sistema do
  let(:conector_api) { instance_double(ConectorApi) }
  let(:sistema) { described_class.new(conector_api) }

  let(:chat_id) { 141_733_544 }
  let(:texto) { 'Hola' }

  describe '#registrar_usuario' do
    it 'delega la operación en ConectorApi y devuelve su resultado' do
      allow(conector_api).to receive(:registrar_usuario)
        .with(chat_id: chat_id, texto: texto)
        .and_return(:esperando_email)

      respuesta = sistema.registrar_usuario(chat_id: chat_id, texto: texto)
      expect(respuesta).to eq(:esperando_email)
    end
  end
end
