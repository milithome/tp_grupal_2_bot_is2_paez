class RecomendacionesPorGusto
  attr_reader :mas_likeada, :mas_vista_decada, :mas_novedosa

  def initialize(mas_likeada, mas_vista_decada, mas_novedosa, ids: {})
    raise RecomendacionInvalida if mas_likeada.nil? || mas_likeada.empty?
    raise RecomendacionInvalida if mas_vista_decada.nil? || mas_vista_decada.empty?
    raise RecomendacionInvalida if mas_novedosa.nil? || mas_novedosa.empty?

    @mas_likeada = mas_likeada
    @mas_vista_decada = mas_vista_decada
    @mas_novedosa = mas_novedosa
    @ids = ids
  end

  def id_contenido(clave)
    @ids.fetch(clave.to_sym)
  end
end

class RecomendacionInvalida < StandardError; end
