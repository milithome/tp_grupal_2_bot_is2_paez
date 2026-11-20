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

    it 'asigna un callback sin acción diferente a cada botón' do
      expect(botones.map(&:callback_data)).to eq(
        ['mi_lista_sin_accion:P1', 'mi_lista_sin_accion:S1', 'mi_lista_sin_accion:M1']
      )
    end

    it 'devuelve un teclado vacío cuando no hay contenidos' do
      expect(described_class.teclado([]).inline_keyboard).to be_empty
    end
  end

  describe '.procesar' do
    let(:message) { double(message: double(chat: double(id: 123))) }
    let(:api) { double }
    let(:bot) { double(api: api) }
    let(:sistema) { instance_double(Sistema) }

    before(:each) do
      allow(ENV).to receive(:fetch).with('API_URL').and_return('http://api')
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
