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
    let(:bot) { double }
    let(:message) { double }

    it 'delega la apertura de opciones en Lista' do
      expect(Lista).to receive(:abrir_opciones).with(bot, message, prefijo: 'novedad:')

      described_class.abrir_opciones(bot, message)
    end
  end
end
