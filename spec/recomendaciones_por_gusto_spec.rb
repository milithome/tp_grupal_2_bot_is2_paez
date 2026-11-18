require 'spec_helper'
require_relative '../app/recomendaciones_por_gusto'

describe RecomendacionesPorGusto do
  it 'Se crea correctamente con las recomendaciones a dar' do
    recomendaciones = described_class.new('Matrix', 'Interstellar', 'Proyecto Salvacion')
    expect(recomendaciones.mas_likeada).to eq 'Matrix'
    expect(recomendaciones.mas_vista_decada).to eq 'Interstellar'
    expect(recomendaciones.mas_novedosa).to eq 'Proyecto Salvacion'
  end

  it 'No se puede crear con mas likeada vacia' do
    expect { described_class.new('', 'Interstellar', 'Proyecto Salvacion') }.to raise_error(RecomendacionInvalida)
  end

  it 'No se puede crear con mas likeada nil' do
    expect { described_class.new(nil, 'Interstellar', 'Proyecto Salvacion') }.to raise_error(RecomendacionInvalida)
  end

  it 'No se puede crear con mas vista de decada vacia' do
    expect { described_class.new('Matrix', '', 'Proyecto Salvacion') }.to raise_error(RecomendacionInvalida)
  end

  it 'No se puede crear con mas vista de decada nil' do
    expect { described_class.new('Matrix', nil, 'Proyecto Salvacion') }.to raise_error(RecomendacionInvalida)
  end

  it 'No se puede crear con mas novedosa vacia' do
    expect { described_class.new('Matrix', 'Interstellar', '') }.to raise_error(RecomendacionInvalida)
  end

  it 'No se puede crear con mas novedosa nil' do
    expect { described_class.new('Matrix', 'Interstellar', nil) }.to raise_error(RecomendacionInvalida)
  end

  it 'Guarda el id de contenido de cada recomendacion' do
    recomendaciones = recomendaciones_con_ids

    expect(recomendaciones.id_contenido('mas_likeada')).to eq 'P002'
    expect(recomendaciones.id_contenido('mas_vista_decada')).to eq 'P003'
    expect(recomendaciones.id_contenido('mas_novedosa')).to eq 'P004'
  end

  def recomendaciones_con_ids
    described_class.new(
      'Matrix', 'Interstellar', 'Proyecto Salvacion',
      ids: { mas_likeada: 'P002', mas_vista_decada: 'P003', mas_novedosa: 'P004' }
    )
  end
end
