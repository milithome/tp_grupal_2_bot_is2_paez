class RecomendacionesPorGusto
  attr_reader :mas_likeada, :mas_vista_decada, :mas_novedosa

  def initialize(mas_likeada, mas_vista_decada, mas_novedosa)
    @mas_likeada = mas_likeada
    @mas_vista_decada = mas_vista_decada
    @mas_novedosa = mas_novedosa
  end
end
