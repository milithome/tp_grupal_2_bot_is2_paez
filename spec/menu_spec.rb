require 'spec_helper'
require_relative '../app/menu'

describe Menu do
  it 'incluye el boton de novedades' do
    teclado = described_class.teclado

    boton_novedades = teclado.inline_keyboard.flatten.find { |boton| boton.callback_data == 'menu_novedades' }

    expect(boton_novedades.text).to eq('Novedades')
  end

  it 'incluye boton de recomendaciones' do
    teclado = described_class.teclado

    boton_novedades = teclado.inline_keyboard.flatten.find { |boton| boton.callback_data == 'menu_recomendaciones' }

    expect(boton_novedades.text).to eq('Recomendaciones')
  end

  it 'incluye boton de mi lista' do
    teclado = described_class.teclado

    boton_novedades = teclado.inline_keyboard.flatten.find { |boton| boton.callback_data == 'menu_mi_lista' }

    expect(boton_novedades.text).to eq('Mi Lista')
  end
end
