require 'spec_helper'
require_relative '../app/detalles'

class DetallesApiTelegramFake
  def send_message(**)
    nil
  end
end

class DetallesBotFake
  attr_reader :api

  def initialize(api)
    @api = api
  end
end

class DetallesChatFake
  attr_reader :id

  def initialize(id)
    @id = id
  end
end

class DetallesMensajeFake
  attr_reader :chat

  def initialize(chat)
    @chat = chat
  end
end

class DetallesCallbackFake
  attr_reader :data, :message

  def initialize(data, message)
    @data = data
    @message = message
  end
end

describe Detalles do
  describe '.texto' do
    let(:detalles) do
      {
        'titulo' => 'La odisea',
        'genero' => 'Drama',
        'anio' => 2026,
        'resumen' => 'Resumen de prueba en inglés',
        'actores' => 'Actor Uno, Actriz Dos',
        'calificacion' => '8.0'
      }
    end

    let(:texto_esperado) do
      "Título: La odisea\n" \
        "Género: Drama\n" \
        "Año: 2026\n" \
        "Resumen (en inglés): Resumen de prueba en inglés\n" \
        "Actores: Actor Uno, Actriz Dos\n" \
        'Calificación: 8.0'
    end

    let(:detalles_locales) do
      {
        'titulo' => 'Rocky',
        'genero' => 'Drama',
        'anio' => 1976
      }
    end

    let(:texto_local_esperado) do
      "Título: Rocky\n" \
        "Género: Drama\n" \
        'Año: 1976'
    end

    it 'formatea los detalles de una película' do
      expect(described_class.texto(detalles)).to eq(texto_esperado)
    end

    it 'muestra únicamente título, género y año cuando no hay información extra' do
      expect(described_class.texto(detalles_locales)).to eq(texto_local_esperado)
    end
  end

  describe '.mostrar' do
    let(:api_telegram) { instance_double(DetallesApiTelegramFake) }
    let(:bot) { DetallesBotFake.new(api_telegram) }
    let(:sistema) { instance_double(Sistema) }

    let(:mensaje) do
      chat = DetallesChatFake.new(123)
      mensaje_original = DetallesMensajeFake.new(chat)

      DetallesCallbackFake.new('detalles:P001', mensaje_original)
    end

    let(:detalles) do
      {
        'titulo' => 'La odisea',
        'genero' => 'Drama',
        'anio' => 2026,
        'resumen' => 'Resumen de prueba en inglés',
        'actores' => 'Actor Uno, Actriz Dos',
        'calificacion' => '8.0'
      }
    end

    before(:each) do
      allow(described_class).to receive(:sistema).and_return(sistema)
      allow(sistema).to receive(:obtener_detalles)
        .with(id_contenido: 'P001')
        .and_return(detalles)
    end

    it 'consulta y muestra los detalles del contenido' do
      expect(api_telegram).to receive(:send_message)
        .with(chat_id: 123, text: described_class.texto(detalles))

      described_class.mostrar(bot, mensaje)
    end
  end
end
