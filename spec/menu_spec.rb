require 'spec_helper'
require_relative '../app/menu'

describe Menu do
  it 'crea un teclado con novedades, recomendaciones y mi lista' do
    teclado = described_class.teclado
    expect(teclado.inline_keyboard.map(&:first).map(&:text)).to eq(['Novedades', 'Recomendaciones', 'Mi Lista'])

    expect(teclado.inline_keyboard.map(&:first).map(&:callback_data)).to eq(%w[menu_novedades menu_recomendaciones menu_mi_lista])
  end
end
