require 'spec_helper'
require "#{File.dirname(__FILE__)}/../app/lista"

describe Lista do
  describe '.teclado' do
    let(:boton) { described_class.teclado('P001').inline_keyboard.flatten.first }

    it 'arma un botón para agregar el contenido a la lista' do
      expect([boton.text, boton.callback_data]).to eq(['Agregar a mi lista', 'lista:agregar:P001'])
    end
  end
end
