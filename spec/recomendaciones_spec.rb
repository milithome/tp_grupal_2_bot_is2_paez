require 'spec_helper'
require_relative '../app/recomendaciones'

describe Recomendaciones do
  let(:botones) { described_class.teclado.inline_keyboard.flatten }

  it 'se muestran los botones para recomendar peliculas, series y miniseries' do
    expect(botones.size).to eq(3)
    assert_existen_botones
  end

  def assert_existen_botones
    expect(botones.map { |boton| [boton.text, boton.callback_data] }).to eq([
                                                                              %w[Películas recomendaciones_peliculas],
                                                                              %w[Series recomendaciones_series],
                                                                              %w[Miniseries recomendaciones_miniseries]
                                                                            ])
  end
end
