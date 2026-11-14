require 'spec_helper'
require "#{File.dirname(__FILE__)}/../app/calificaciones"

describe Calificaciones do
  let(:api) { double }
  let(:bot) { double(api: api) }
  let(:sistema) { instance_double(Sistema) }

  before(:each) do
    allow(api).to receive(:answer_callback_query)
    allow(api).to receive(:send_message)
    allow(api).to receive(:edit_message_reply_markup)
  end

  def callback(dato, chat_id: 141_733_544)
    chat = double(id: chat_id)
    mensaje = double(chat: chat, message_id: 626)
    double(id: '608740940475689651', data: dato, message: mensaje)
  end

  def datos_invalidos
    ['novedades_peliculas', 'calificar:P1112', 'calificar:P1112:6', 'calificar:X1112:4']
  end

  def confirmacion
    'Calificaste con 4/5 la película Matrix.'
  end

  def stub_calificacion(resultado)
    allow(Calificaciones).to receive(:sistema).and_return(sistema)
    allow(sistema).to receive(:calificar_contenido)
      .with(chat_id: 141_733_544, id_contenido: 'P1112', calificacion: 4)
      .and_return(resultado)
  end

  def stub_error(error)
    allow(Calificaciones).to receive(:sistema).and_return(sistema)
    allow(sistema).to receive(:calificar_contenido).and_raise(error)
  end

  describe '.procesar' do
    it 'responde el callback y no envía nada si los datos no son de calificación' do
      expect(api).to receive(:answer_callback_query).with(callback_query_id: '608740940475689651').exactly(4).times
      expect(api).not_to receive(:send_message)

      datos_invalidos.each { |dato| described_class.procesar(bot, callback(dato)) }
    end

    it 'registra la calificación y envía el mensaje que devuelve la API' do
      stub_calificacion(estado: :calificacion_registrada, mensaje: confirmacion)
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: confirmacion)

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end

    it 'mantiene el teclado inline después de confirmar la calificación' do
      stub_calificacion(estado: :calificacion_registrada, mensaje: confirmacion)

      expect(api).not_to receive(:edit_message_reply_markup)

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end

    it 'informa que el contenido ya fue calificado' do
      stub_calificacion(estado: :contenido_ya_calificado)

      expect(api).to receive(:send_message).with(
        chat_id: 141_733_544,
        text: 'Ya calificaste este contenido.'
      )

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end

    it 'muestra el mensaje de error si la API rechaza la calificación' do
      stub_calificacion(estado: :calificacion_invalida)
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: Calificaciones::MENSAJE_ERROR)
      expect(api).not_to receive(:edit_message_reply_markup)

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end

    it 'muestra el mensaje de error si el contenido no existe' do
      stub_calificacion(estado: :contenido_no_existe)
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: Calificaciones::MENSAJE_ERROR)

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end

    it 'muestra el mensaje de error si falla la conexión con la API' do
      stub_error(ErrorConexionApi.new('boom'))
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: Calificaciones::MENSAJE_ERROR)

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end

    it 'muestra el mensaje de error si la API devuelve una respuesta inesperada' do
      stub_error(ErrorRespuestaApi.new('HTTP 500'))
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: Calificaciones::MENSAJE_ERROR)

      described_class.procesar(bot, callback('calificar:P1112:4'))
    end
  end
end
