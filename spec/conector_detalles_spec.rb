require 'spec_helper'
require_relative '../app/conector_detalles'

describe ConectorDetalles do
  let(:api_url) { 'http://limay-api' }
  let(:connection) { Faraday.new(url: api_url) }
  let(:conector) { described_class.new(connection) }
  let(:id_contenido) { 'P001' }

  let(:detalles_esperados) do
    {
      'titulo' => 'La odisea',
      'genero' => 'Drama',
      'anio' => 2026,
      'resumen' => 'Resumen de prueba en inglés',
      'actores' => 'Actor Uno, Actriz Dos',
      'calificacion' => '8.0'
    }
  end

  before(:each) do
    stub_request(:get, "#{api_url}/contenidos/#{id_contenido}/detalles")
      .to_return(status: 200, body: detalles_esperados.to_json)
  end

  it 'obtiene los detalles de un contenido' do
    expect(conector.obtener_detalles(id_contenido: id_contenido)).to eq(detalles_esperados)
  end

  it 'levanta ErrorRespuestaApi cuando la API responde con error' do
    stub_request(:get, "#{api_url}/contenidos/#{id_contenido}/detalles")
      .to_return(status: 404, body: { error: 'contenido_no_existe' }.to_json)

    expect do
      conector.obtener_detalles(id_contenido: id_contenido)
    end.to raise_error(ErrorRespuestaApi, /404/)
  end

  it 'levanta ErrorConexionApi si falla la conexión' do
    stub_request(:get, "#{api_url}/contenidos/#{id_contenido}/detalles")
      .to_raise(Faraday::ConnectionFailed.new('boom'))

    expect do
      conector.obtener_detalles(id_contenido: id_contenido)
    end.to raise_error(ErrorConexionApi, /boom/)
  end
end
