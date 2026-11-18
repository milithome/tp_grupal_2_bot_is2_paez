require 'spec_helper'
require_relative '../app/lista'
require_relative '../app/novedades'

describe Novedades do
  describe '.teclado_novedades' do
    let(:novedades) do
      [
        { 'id_contenido' => 'S101', 'titulo' => 'House of the Dragon', 'temporada' => '1', 'cap' => '1' },
        { 'id_contenido' => 'S102', 'titulo' => 'Stranger Things', 'temporada' => '4', 'cap' => '9' }
      ]
    end

    let(:botones) { described_class.teclado_novedades(novedades, 'series').inline_keyboard.flatten }

    it 'arma un botón por novedad con su id_contenido' do
      expect(botones.map { |boton| [boton.text, boton.callback_data] }).to eq([
                                                                                ['House of the Dragon (T1C1)', 'novedad:S101'],
                                                                                ['Stranger Things (T4C9)', 'novedad:S102']
                                                                              ])
    end
  end

  describe '.abrir_opciones' do
    let(:api) { double }
    let(:bot) { double(api: api) }
    let(:chat) { double(id: 141_733_544) }

    before(:each) do
      allow(api).to receive(:send_message)
    end

    def opciones(texto, id_contenido)
      {
        chat_id: 141_733_544,
        text: texto,
        reply_markup: Lista.teclado(id_contenido)
      }
    end

    def callback(data)
      teclado = described_class.teclado_novedades(
        [{ 'id_contenido' => 'P001', 'titulo' => 'Matrix' }], 'peliculas'
      )
      double(data: data, message: double(chat: chat, reply_markup: teclado))
    end

    it 'envía el texto del botón tocado con las opciones de lista' do
      expect(api).to receive(:send_message).with(opciones('Matrix', 'P001'))

      described_class.abrir_opciones(bot, callback('novedad:P001'))
    end

    it 'usa un texto por defecto si no encuentra el botón' do
      mensaje = double(chat: chat, reply_markup: nil)
      callback = double(data: 'novedad:P001', message: mensaje)
      expect(api).to receive(:send_message).with(opciones(described_class::TEXTO_OPCIONES, 'P001'))

      described_class.abrir_opciones(bot, callback)
    end
  end
end
