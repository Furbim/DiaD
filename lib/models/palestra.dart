/// A classe abstrata [Palestra] serve como um modelo base para todos os tipos de veículos.
/// Ela define as propriedades comuns que todo veículo deve ter.
/// Uma classe abstrata não pode ser instanciada diretamente.
abstract class Palestra {
  /// O nome do modelo do veículo.
  final String titulo;

  /// O preço do veículo.
  final DateTime data;
  final String horario;

  /// Uma breve descrição do veículo.
  final String local;
  final String descricao;

  final int vagas;

  final String imagemUrl;

  // Construtor constante para as propriedades comuns.
  const Palestra(
      {required this.titulo,
      required this.data,
      required this.horario,
      required this.local,
      required this.descricao,
      required this.vagas,
      required this.imagemUrl,
      });

 
}
