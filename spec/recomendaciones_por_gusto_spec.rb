require 'spec_helper'
require_relative '../app/recomendaciones_por_gusto'

describe RecomendacionesPorGusto do
  it 'Se crea correctamente con las recomendaciones a dar' do
    recomendaciones = described_class.new('Matrix', 'Interstellar', 'Proyecto Salvacion')
    expect(recomendaciones.mas_likeada).to eq 'Matrix'
    expect(recomendaciones.mas_vista_decada).to eq 'Interstellar'
    expect(recomendaciones.mas_novedosa).to eq 'Proyecto Salvacion'
  end
end
