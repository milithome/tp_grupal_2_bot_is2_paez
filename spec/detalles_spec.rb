require 'spec_helper'
require_relative '../app/detalles'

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

    it 'formatea los detalles de una película' do
      expect(described_class.texto(detalles)).to eq(texto_esperado)
    end
  end
end
