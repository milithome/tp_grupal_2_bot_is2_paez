require 'spec_helper'
require_relative '../app/conector_api'
require_relative '../app/sistema'

describe Sistema do
  let(:conector_api) { instance_double(ConectorApi) }
  let(:sistema) { described_class.new(conector_api) }

  let(:chat_id) { 141_733_544 }
  let(:texto) { 'Hola' }

  describe '#registrar_usuario' do
    it 'delega la operación en ConectorApi y devuelve su resultado' do
      allow(conector_api).to receive(:registrar_usuario)
        .with(chat_id: chat_id, texto: texto)
        .and_return(:esperando_email)

      respuesta = sistema.registrar_usuario(chat_id: chat_id, texto: texto)
      expect(respuesta).to eq(:esperando_email)
    end
  end

  describe '#obtener_novedades' do
    it 'delega la consulta en ConectorApi' do
      allow(conector_api).to receive(:obtener_novedades)
        .with(tipo: 'peliculas')
        .and_return({ tipo: 'peliculas', novedades: [], mensaje: 'Sin novedades' })

      respuesta = sistema.obtener_novedades(tipo: 'peliculas')

      expect(respuesta[:mensaje]).to eq('Sin novedades')
    end
  end

  describe '#obtener_recomendaciones' do
    it 'delega la consulta en ConectorApi y crea las recomendaciones por gusto' do
      allow(conector_api).to receive(:obtener_recomendaciones)
        .with(contenido: 'series', chat_id: chat_id)
        .and_return(resultado_recomendaciones)

      expect(obtener).to have_attributes(mas_likeada: 'Chernobyl', mas_vista_decada: 'Devs', mas_novedosa: 'Vision Quest')
    end

    it 'agrega (Volver a ver) a la mas likeada cuando ya fue vista' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(recomendaciones_con_mas_likeada_vista)

      expect(obtener.mas_likeada).to eq('Chernobyl (Volver a ver)')
    end

    it 'agrega (Volver a ver) a la mas vista de la decada cuando ya fue vista' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(recomendaciones_con_mas_vista_decada_vista)

      expect(obtener.mas_vista_decada).to eq('Devs (Volver a ver)')
    end

    it 'agrega (Volver a ver) a la mas novedosa cuando ya fue vista' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(recomendaciones_con_mas_novedosa_vista)

      expect(obtener.mas_novedosa).to eq('Vision Quest (Volver a ver)')
    end

    it 'convierte un JSON inválido en ErrorRespuestaApi' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_raise(JSON::ParserError)

      expect { obtener }.to raise_error(ErrorRespuestaApi, /recomendaciones inválidas/)
    end

    it 'convierte una respuesta incompleta en ErrorRespuestaApi' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(resultado_incompleto)

      expect { obtener }.to raise_error(ErrorRespuestaApi, /recomendaciones inválidas/)
    end

    it 'convierte un nombre vacío en ErrorRespuestaApi' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(resultado_con_nombre_vacio)

      expect { obtener }.to raise_error(ErrorRespuestaApi, /recomendaciones inválidas/)
    end

    it 'expone el id de contenido de cada recomendación' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(resultado_recomendaciones)

      recomendaciones = obtener

      expect(recomendaciones.id_contenido('mas_likeada')).to eq('S001')
      expect(recomendaciones.id_contenido('mas_novedosa')).to eq('S003')
    end

    it 'convierte una recomendación sin id en ErrorRespuestaApi' do
      allow(conector_api).to receive(:obtener_recomendaciones).and_return(recomendaciones_sin_id)

      expect { obtener }.to raise_error(ErrorRespuestaApi, /recomendaciones inválidas/)
    end

    def obtener
      sistema.obtener_recomendaciones(contenido: 'series', chat_id: chat_id)
    end

    def resultado_recomendaciones
      {
        'mas_likeada' => { 'nombre' => 'Chernobyl', 'id_contenido' => 'S001', 'vista' => false },
        'mas_vista_decada' => { 'nombre' => 'Devs', 'id_contenido' => 'S002', 'vista' => false },
        'mas_novedosa' => { 'nombre' => 'Vision Quest', 'id_contenido' => 'S003', 'vista' => false }
      }
    end

    def resultado_incompleto
      resultado_recomendaciones.reject { |clave, _| clave == 'mas_novedosa' }
    end

    def resultado_con_nombre_vacio
      resultado_recomendaciones.merge('mas_likeada' => { 'nombre' => '', 'vista' => false })
    end

    def recomendaciones_con_mas_likeada_vista
      resultado_recomendaciones.merge(
        'mas_likeada' => resultado_recomendaciones['mas_likeada'].merge('vista' => true)
      )
    end

    def recomendaciones_con_mas_vista_decada_vista
      resultado_recomendaciones.merge(
        'mas_vista_decada' => resultado_recomendaciones['mas_vista_decada'].merge('vista' => true)
      )
    end

    def recomendaciones_con_mas_novedosa_vista
      resultado_recomendaciones.merge(
        'mas_novedosa' => resultado_recomendaciones['mas_novedosa'].merge('vista' => true)
      )
    end

    def resultado_con_nombre_vacio
      resultado_recomendaciones.merge(
        'mas_likeada' => resultado_recomendaciones['mas_likeada'].merge('nombre' => '')
      )
    end

    def recomendaciones_sin_id
      resultado_recomendaciones.merge(
        'mas_novedosa' => { 'nombre' => 'Vision Quest', 'vista' => false }
      )
    end
  end

  describe '#obtener_estado_registro?' do
    it 'consulta al conector si el usuario está registrado' do
      conector_api = instance_double(ConectorApi)
      sistema = described_class.new(conector_api)

      allow(conector_api).to receive(:obtener_estado_registro).with(chat_id: 141_733_544).and_return(:registro_exitoso)

      expect(sistema.obtener_estado_registro(chat_id: 141_733_544)).to be(:registro_exitoso)
    end
  end

  describe '#calificar_contenido' do
    def calificar
      sistema.calificar_contenido(
        chat_id: 141_733_544, id_contenido: 'P001', calificacion: 4
      )
    end

    def stub_calificacion(resultado)
      allow(conector_api).to receive(:calificar_contenido)
        .with(chat_id: 141_733_544, id_contenido: 'P001', calificacion: 4)
        .and_return(resultado)
    end

    it 'delega la calificación en ConectorApi y devuelve su resultado' do
      stub_calificacion(estado: :calificacion_registrada, mensaje: 'Confirmación')

      expect(calificar).to eq(estado: :calificacion_registrada, mensaje: 'Confirmación')
    end
  end

  describe '#agregar_a_lista' do
    let(:mensaje) { 'La película Matrix se agregó correctamente a tu lista.' }

    def agregar
      sistema.agregar_a_lista(chat_id: chat_id, id_contenido: 'P001')
    end

    def stub_agregar(resultado)
      allow(conector_api).to receive(:agregar_a_lista)
        .with(chat_id: chat_id, id_contenido: 'P001')
        .and_return(resultado)
    end

    it 'delega el alta en ConectorApi y devuelve su resultado' do
      stub_agregar(estado: :contenido_agregado, mensaje: mensaje)

      expect(agregar).to eq(estado: :contenido_agregado, mensaje: mensaje)
    end
  end

  describe '#eliminar_de_lista' do
    it 'delega la eliminación en ConectorApi' do
      allow(conector_api).to receive(:eliminar_de_lista)
        .with(chat_id: chat_id, id_contenido: 'P001')
        .and_return(estado: :contenido_eliminado, mensaje: 'Eliminado')

      expect(sistema.eliminar_de_lista(chat_id: chat_id, id_contenido: 'P001'))
        .to eq(estado: :contenido_eliminado, mensaje: 'Eliminado')
    end
  end

  describe '#obtener_detalles' do
    before(:each) do
      allow(conector_api)
        .to receive(:obtener_detalles)
        .with(id_contenido: 'P001')
        .and_return({})
    end

    it 'obtiene los detalles mediante el conector de API' do
      expect(sistema.obtener_detalles(id_contenido: 'P001')).to eq({})
    end
  end
end
