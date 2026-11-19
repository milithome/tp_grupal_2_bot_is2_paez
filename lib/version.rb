class Version
  MAYOR = 0
  MINOR = 4
<<<<<<< HEAD
  PATCH = 0
=======
  PATCH = 1
>>>>>>> 224802629e9103923e2858d92fddb7dfa7a07e95

  def self.current
    "#{MAYOR}.#{MINOR}.#{PATCH}"
  end
end
