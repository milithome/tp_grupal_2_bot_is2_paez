require 'spec_helper'
require_relative '../app/bienvenida'

describe Bienvenida do
  it 'devuelve el botón para registrarse' do
    boton = described_class.teclado.inline_keyboard.first.first
    expect(boton.text).to eq('Registrarme')
    expect(boton.callback_data).to eq('iniciar_registro')
  end
end
