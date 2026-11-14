require 'spec_helper'
require "#{File.dirname(__FILE__)}/../app/calificaciones"

describe Calificaciones do
  let(:api) { double }
  let(:bot) { double(api: api) }

  before(:each) do
    allow(api).to receive(:answer_callback_query)
    allow(api).to receive(:send_message)
  end

  def callback(dato, chat_id: 141_733_544)
    chat = double(id: chat_id)
    mensaje = double(chat: chat, message_id: 626)
    double(id: '608740940475689651', data: dato, message: mensaje)
  end

  def datos_invalidos
    ['novedades_peliculas', 'calificar:P1112', 'calificar:P1112:6', 'calificar:X1112:4']
  end

  describe '.procesar' do
    it 'responde el callback y no envía nada si los datos no son de calificación' do
      expect(api).to receive(:answer_callback_query).with(callback_query_id: '608740940475689651').exactly(4).times
      expect(api).not_to receive(:send_message)

      datos_invalidos.each { |dato| described_class.procesar(bot, callback(dato)) }
    end
  end
end
