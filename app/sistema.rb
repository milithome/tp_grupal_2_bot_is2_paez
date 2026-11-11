class Sistema
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar_usuario(chat_id:, texto:)
    @conector_api.registrar_usuario(
      chat_id: chat_id,
      texto: texto
    )
  end

  def obtener_novedades(tipo:)
    @conector_api.obtener_novedades(tipo: tipo)
  end
end
