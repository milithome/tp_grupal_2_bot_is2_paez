require 'spec_helper'
require "#{File.dirname(__FILE__)}/../app/lista"

describe Lista do
  let(:api) { double }
  let(:bot) { double(api: api) }
  let(:sistema) { instance_double(Sistema) }

  before(:each) do
    allow(api).to receive(:answer_callback_query)
    allow(api).to receive(:send_message)
    allow(described_class).to receive(:sistema).and_return(sistema)
  end

  def callback(dato, chat_id: 141_733_544)
    chat = double(id: chat_id)
    mensaje = double(chat: chat)
    double(id: '608740940475689651', data: dato, message: mensaje)
  end

  def stub_agregar(resultado)
    allow(sistema).to receive(:agregar_a_lista)
      .with(chat_id: 141_733_544, id_contenido: 'P001')
      .and_return(resultado)
  end

  def stub_error(error)
    allow(sistema).to receive(:agregar_a_lista).and_raise(error)
  end

  describe '.teclado' do
    let(:boton) { described_class.teclado('P001').inline_keyboard.flatten.first }

    it 'arma un botón para agregar el contenido a la lista' do
      expect([boton.text, boton.callback_data]).to eq(['Agregar a mi lista', 'lista:agregar:P001'])
    end

    it 'arma un botón para ver los detalles del contenido' do
      boton_detalles = described_class.teclado('P001').inline_keyboard.flatten.last

      expect([boton_detalles.text, boton_detalles.callback_data])
        .to eq(['Detalles', 'detalles:P001'])
    end
  end

  describe '.procesar' do
    it 'informa que el contenido se agregó a la lista' do
      stub_agregar(estado: :contenido_agregado, mensaje: 'La película Matrix se agregó correctamente a tu lista.')

      expect(api).to receive(:send_message)
        .with(chat_id: 141_733_544, text: 'La película Matrix se agregó correctamente a tu lista.')

      described_class.procesar(bot, callback('lista:agregar:P001'))
    end

    it 'informa que el contenido ya se encuentra en la lista' do
      stub_agregar(estado: :contenido_ya_en_lista, mensaje: 'El contenido ya se encuentra en la lista.')

      expect(api).to receive(:send_message)
        .with(chat_id: 141_733_544, text: 'El contenido ya se encuentra en la lista.')

      described_class.procesar(bot, callback('lista:agregar:P001'))
    end

    it 'solo responde el callback si los datos no son de lista' do
      expect(api).to receive(:answer_callback_query).twice
      expect(api).not_to receive(:send_message)
      expect(sistema).not_to receive(:agregar_a_lista)

      ['otra_cosa', 'lista:agregar:X001'].each { |dato| described_class.procesar(bot, callback(dato)) }
    end

    it 'muestra el mensaje de error si el contenido no existe' do
      stub_agregar(estado: :contenido_no_existe)
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: described_class::MENSAJE_ERROR)

      described_class.procesar(bot, callback('lista:agregar:P001'))
    end

    it 'muestra el mensaje de error si falla la conexión con la API' do
      stub_error(ErrorConexionApi.new('boom'))
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: described_class::MENSAJE_ERROR)

      described_class.procesar(bot, callback('lista:agregar:P001'))
    end

    it 'muestra el mensaje de error si la API devuelve una respuesta inesperada' do
      stub_error(ErrorRespuestaApi.new('HTTP 500'))
      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: described_class::MENSAJE_ERROR)

      described_class.procesar(bot, callback('lista:agregar:P001'))
    end
  end

  describe '.abrir_opciones' do
    let(:api) { double }
    let(:bot) { double(api: api) }
    let(:chat) { double(id: 141_733_544) }

    def teclado(texto, callback_data)
      Telegram::Bot::Types::InlineKeyboardMarkup.new(
        inline_keyboard: [[Telegram::Bot::Types::InlineKeyboardButton.new(text: texto, callback_data: callback_data)]]
      )
    end

    def opciones(texto, id_contenido)
      { chat_id: 141_733_544, text: texto, reply_markup: described_class.teclado(id_contenido) }
    end

    it 'envía el texto del botón tocado con las opciones de lista' do
      mensaje = double(data: 'novedad:P001',
                       message: double(chat: chat, reply_markup: teclado('Matrix', 'novedad:P001')))
      expect(api).to receive(:send_message).with(opciones('Matrix', 'P001'))

      described_class.abrir_opciones(bot, mensaje, prefijo: 'novedad:')
    end

    it 'usa un texto por defecto si no encuentra el botón' do
      mensaje = double(data: 'novedad:P001', message: double(chat: chat, reply_markup: nil))
      expect(api).to receive(:send_message).with(opciones(described_class::TEXTO_OPCIONES, 'P001'))

      described_class.abrir_opciones(bot, mensaje, prefijo: 'novedad:')
    end
  end
end
