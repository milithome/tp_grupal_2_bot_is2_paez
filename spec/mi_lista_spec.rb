require 'spec_helper'
require_relative '../app/mi_lista'

describe MiLista do
  describe '.teclado' do
    let(:contenidos) do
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

    let(:botones) do
      described_class.teclado(contenidos).inline_keyboard.flatten
    end

    it 'muestra los contenidos en una columna' do
      expect(botones.size).to eq(3)
    end

    it 'muestra los títulos y datos correspondientes' do
      expect(botones.map(&:text)).to eq([
                                          'Volver al futuro',
                                          'Breaking Bad (T1C1)',
                                          'Chernobyl (C1)'
                                        ])
    end

    it 'identifica cada botón por el id de contenido' do
      expect(botones.map(&:callback_data)).to eq(
        ['mi_lista:contenido:P1', 'mi_lista:contenido:S1', 'mi_lista:contenido:M1']
      )
    end

    it 'devuelve un teclado vacío cuando no hay contenidos' do
      expect(described_class.teclado([]).inline_keyboard).to be_empty
    end
  end

  describe '.teclado_opciones' do
    let(:boton) { described_class.teclado_opciones('P1').inline_keyboard.flatten.first }

    it 'arma un botón para eliminar el contenido' do
      expect([boton.text, boton.callback_data])
        .to eq(['Eliminar de mi lista', 'mi_lista:eliminar:P1'])
    end

    it 'arma un botón para ver los detalles del contenido' do
      boton_detalles = described_class.teclado_opciones('P1')
                                      .inline_keyboard
                                      .flatten
                                      .last

      expect([boton_detalles.text, boton_detalles.callback_data]).to eq(['Detalles', 'detalles:P1'])
    end
  end

  describe '.abrir_opciones' do
    let(:api) { double }
    let(:bot) { double(api: api) }

    it 'envía el título del contenido y sus opciones' do
      expect(api).to receive(:send_message)
        .with(chat_id: 123, text: 'Volver al futuro', reply_markup: described_class.teclado_opciones('P1'))

      described_class.abrir_opciones(bot, mensaje_con_contenido('P1'))
    end

    it 'usa un texto por defecto si no encuentra el botón' do
      expect(api).to receive(:send_message)
        .with(chat_id: 123, text: described_class::TEXTO_OPCIONES, reply_markup: described_class.teclado_opciones('P1'))

      described_class.abrir_opciones(bot, mensaje_con_contenido('P1', sin_teclado: true))
    end

    def mensaje_con_contenido(id, sin_teclado: false)
      teclado = sin_teclado ? nil : described_class.teclado([contenido(id)])

      double(
        data: "mi_lista:contenido:#{id}",
        message: double(chat: double(id: 123), reply_markup: teclado)
      )
    end

    def contenido(id)
      { 'tipo' => 'pelicula', 'titulo' => 'Volver al futuro', 'id_contenido' => id }
    end
  end

  describe '.eliminar' do
    let(:api) { double }
    let(:bot) { double(api: api) }
    let(:sistema) { instance_double(Sistema) }

    before(:each) do
      allow(described_class).to receive(:sistema).and_return(sistema)
    end

    it 'elimina el contenido y muestra el mensaje de la API' do
      allow(sistema).to receive(:eliminar_de_lista)
        .with(chat_id: 123, id_contenido: 'P1')
        .and_return(estado: :contenido_eliminado, mensaje: 'Se eliminó')

      expect(api).to receive(:send_message).with(chat_id: 123, text: 'Se eliminó')

      described_class.eliminar(bot, mensaje_eliminar('P1'))
    end

    it 'muestra el mensaje cuando el contenido ya no está en la lista' do
      allow(sistema).to receive(:eliminar_de_lista)
        .and_return(estado: :contenido_no_en_lista, mensaje: 'No está en la lista')

      expect(api).to receive(:send_message).with(chat_id: 123, text: 'No está en la lista')

      described_class.eliminar(bot, mensaje_eliminar('P1'))
    end

    it 'muestra un mensaje de error si falla la API' do
      allow(sistema).to receive(:eliminar_de_lista).and_raise(ErrorConexionApi.new('boom'))

      expect(api).to receive(:send_message).with(chat_id: 123, text: described_class::MENSAJE_ERROR)

      described_class.eliminar(bot, mensaje_eliminar('P1'))
    end

    def mensaje_eliminar(id)
      double(
        data: "mi_lista:eliminar:#{id}",
        message: double(chat: double(id: 123))
      )
    end
  end

  describe '.procesar' do
    let(:message) { double(message: double(chat: double(id: 123))) }
    let(:api) { double }
    let(:bot) { double(api: api) }
    let(:sistema) { instance_double(Sistema) }

    before(:each) do
      allow(ENV).to receive(:fetch).with('API_URL').and_return('http://api')
      allow(ENV).to receive(:fetch).with('TOKEN').and_return('token-de-prueba')
      allow(ConectorApi).to receive(:new).and_return(double)
      allow(Sistema).to receive(:new).and_return(sistema)
    end

    it 'muestra un mensaje cuando la lista está vacía' do
      allow(sistema).to receive(:obtener_contenidos).and_return([])
      expect_mensaje(described_class::MENSAJE_LISTA_VACIA)
      described_class.procesar(bot, message)
    end

    it 'muestra el menú cuando hay contenidos' do
      allow(sistema).to receive(:obtener_contenidos).and_return(
        [{ 'tipo' => 'pelicula', 'titulo' => 'Volver al futuro', 'id_contenido' => 'P1' }]
      )
      expect_mensaje(described_class::TEXTO_MENU)
      described_class.procesar(bot, message)
    end

    def expect_mensaje(texto)
      expect(api).to receive(:send_message).with(
        hash_including(chat_id: 123, text: texto)
      )
    end
  end
end
