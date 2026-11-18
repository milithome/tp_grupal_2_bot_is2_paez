class RecomendacionesPorGusto
  attr_reader :mas_likeada, :mas_vista_decada, :mas_novedosa

  def initialize(mas_likeada, mas_vista_decada, mas_novedosa)
    raise RecomendacionInvalida if mas_likeada.nil? || mas_likeada.empty?
    raise RecomendacionInvalida if mas_vista_decada.empty?

    @mas_likeada = mas_likeada
    @mas_vista_decada = mas_vista_decada
    @mas_novedosa = mas_novedosa
  end
end

class RecomendacionInvalida < StandardError; end
