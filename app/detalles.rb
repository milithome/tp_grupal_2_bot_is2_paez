class Detalles
  def self.texto(detalles)
    lineas = [
      "Título: #{detalles.fetch('titulo')}",
      "Género: #{detalles.fetch('genero')}",
      "Año: #{detalles.fetch('anio')}"
    ]

    agregar(lineas, 'Temporadas', detalles['temporadas'])
    agregar(lineas, 'Resumen (en inglés)', detalles['resumen'])
    agregar(lineas, 'Actores', detalles['actores'])
    agregar(lineas, 'Calificación', detalles['calificacion'])

    lineas.join("\n")
  end

  def self.agregar(lineas, etiqueta, valor)
    return if valor.nil? || valor.to_s.strip.empty?

    lineas << "#{etiqueta}: #{valor}"
  end

  private_class_method :agregar
end
