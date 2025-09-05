/// A classe abstrata [Estudante] serve como um modelo base para todos os tipos de veículos.
/// Ela define as propriedades comuns que todo veículo deve ter.
/// Uma classe abstrata não pode ser instanciada diretamente.
abstract class Estudante {
  /// O nome do modelo do veículo.
  final String nome;
  /// O preço do veículo.
  final int matricula;

  // Construtor constante para as propriedades comuns.
  const Estudante({
    required this.nome,
    required this.matricula
  });
}

