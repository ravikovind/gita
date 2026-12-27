import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_edge_ai/flutter_edge_ai.dart';

/// Metadata for a downloadable on-device GGUF model.
class EdgeAiModelPreset {
  const EdgeAiModelPreset({
    required this.id,
    required this.displayName,
    required this.description,
    required this.filename,
    required this.url,
    required this.approximateSize,
    required this.recommendedRam,
    this.modelType = ModelType.general,
    this.fileType = ModelFileType.gguf,
  });

  final String id;
  final String displayName;
  final String description;
  final String filename;
  final String url;
  final String approximateSize;
  final String recommendedRam;
  final ModelType modelType;
  final ModelFileType fileType;

  static const EdgeAiModelPreset gemma3LiteRt = EdgeAiModelPreset(
    id: 'Gemma3-1B-IT_multi-prefill-seq_q4_ekv4096.litertlm',
    displayName: 'Google Gemma 3 1B (LiteRT-LM)',
    description:
        'Google AI Edge Gallery runtime (.litertlm). Fast XNNPACK/GPU inference on mobile.',
    filename: 'Gemma3-1B-IT_multi-prefill-seq_q4_ekv4096.litertlm',
    url:
        'https://huggingface.co/litert-community/Gemma3-1B-IT/resolve/main/Gemma3-1B-IT_multi-prefill-seq_q4_ekv4096.litertlm',
    approximateSize: '~550 MB',
    recommendedRam: '3GB+ RAM',
    modelType: ModelType.gemmaIt,
    fileType: ModelFileType.litertlm,
  );

  static const EdgeAiModelPreset gemma4E2bLiteRt = EdgeAiModelPreset(
    id: 'gemma-4-E2B-it.litertlm',
    displayName: 'Google Gemma 4 E2B (LiteRT-LM)',
    description:
        'Google Gemma 4 E2B in LiteRT-LM format (same as AI Edge Gallery). High quality.',
    filename: 'gemma-4-E2B-it.litertlm',
    url:
        'https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/main/gemma-4-E2B-it.litertlm',
    approximateSize: '~1.9 GB',
    recommendedRam: '4GB+ RAM',
    modelType: ModelType.gemmaIt,
    fileType: ModelFileType.litertlm,
  );

  static const EdgeAiModelPreset smolLm2Mini = EdgeAiModelPreset(
    id: 'SmolLM2-360M-Instruct-Q4_K_M.gguf',
    displayName: 'SmolLM2 360M (Ultra-Light)',
    description:
        'Tiny 271 MB Hugging Face model. Fastest download and lowest RAM usage for basic English Q&A.',
    filename: 'SmolLM2-360M-Instruct-Q4_K_M.gguf',
    url:
        'https://huggingface.co/bartowski/SmolLM2-360M-Instruct-GGUF/resolve/main/SmolLM2-360M-Instruct-Q4_K_M.gguf',
    approximateSize: '~271 MB',
    recommendedRam: '2GB+ RAM',
  );

  static const EdgeAiModelPreset gemma3 = EdgeAiModelPreset(
    id: 'gemma-3-1b-it-Q4_K_M.gguf',
    displayName: 'Google Gemma 3 1B (Fast)',
    description:
        'Google lightweight instruction model. Fast on mobile with clean, grounded English answers.',
    filename: 'gemma-3-1b-it-Q4_K_M.gguf',
    url:
        'https://huggingface.co/unsloth/gemma-3-1b-it-GGUF/resolve/main/gemma-3-1b-it-Q4_K_M.gguf',
    approximateSize: '~806 MB',
    recommendedRam: '3GB+ RAM',
  );

  static const EdgeAiModelPreset gemma4E2b = EdgeAiModelPreset(
    id: 'gemma-4-E2B-it-Q4_K_M.gguf',
    displayName: 'Google Gemma 4 E2B (High Quality)',
    description:
        'Google Gemma 4 effective-2B model. Higher reasoning quality for desktop & high-RAM (6GB+) phones.',
    filename: 'gemma-4-E2B-it-Q4_K_M.gguf',
    url:
        'https://huggingface.co/unsloth/gemma-4-E2B-it-GGUF/resolve/main/gemma-4-E2B-it-Q4_K_M.gguf',
    approximateSize: '~3.1 GB',
    recommendedRam: '6GB+ RAM',
  );

  static const EdgeAiModelPreset llama32 = EdgeAiModelPreset(
    id: 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    displayName: 'Meta Llama 3.2 1B (Fast)',
    description:
        'Meta edge-optimized 1B model. Fast inference and strong instruction following on mobile CPUs.',
    filename: 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    url:
        'https://huggingface.co/bartowski/Llama-3.2-1B-Instruct-GGUF/resolve/main/Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    approximateSize: '~808 MB',
    recommendedRam: '3GB+ RAM',
  );

  static const EdgeAiModelPreset smolLm2 = EdgeAiModelPreset(
    id: 'SmolLM2-1.7B-Instruct-Q4_K_M.gguf',
    displayName: 'Hugging Face SmolLM2 1.7B',
    description:
        'Open Apache 2.0 model by Hugging Face. Balanced English reasoning in a compact footprint.',
    filename: 'SmolLM2-1.7B-Instruct-Q4_K_M.gguf',
    url:
        'https://huggingface.co/bartowski/SmolLM2-1.7B-Instruct-GGUF/resolve/main/SmolLM2-1.7B-Instruct-Q4_K_M.gguf',
    approximateSize: '~1.06 GB',
    recommendedRam: '4GB+ RAM',
  );

  static const EdgeAiModelPreset qwen3Fast = EdgeAiModelPreset(
    id: 'Qwen3-0.6B-Q4_K_M.gguf',
    displayName: 'Qwen3 0.6B (Fast, EN + HI)',
    description:
        'Ultra-fast sub-1B 4-bit model with English & Hindi support. Best for low-RAM devices and Web.',
    filename: 'Qwen3-0.6B-Q4_K_M.gguf',
    url:
        'https://huggingface.co/unsloth/Qwen3-0.6B-GGUF/resolve/main/Qwen3-0.6B-Q4_K_M.gguf',
    approximateSize: '~400 MB',
    recommendedRam: '2GB+ RAM',
  );

  static const EdgeAiModelPreset qwen3Quality = EdgeAiModelPreset(
    id: 'Qwen3-1.7B-Q4_K_M.gguf',
    displayName: 'Qwen3 1.7B (Balanced, EN + HI)',
    description:
        'Stronger English, Hindi & Sanskrit-context reasoning in 4-bit quantization.',
    filename: 'Qwen3-1.7B-Q4_K_M.gguf',
    url:
        'https://huggingface.co/unsloth/Qwen3-1.7B-GGUF/resolve/main/Qwen3-1.7B-Q4_K_M.gguf',
    approximateSize: '~1.28 GB',
    recommendedRam: '4GB+ RAM',
  );

  static const List<EdgeAiModelPreset> presets = <EdgeAiModelPreset>[
    gemma3,
    gemma4E2bLiteRt,
    smolLm2Mini,
    llama32,
    smolLm2,
    qwen3Fast,
    qwen3Quality,
  ];

  /// Quality-ranked order (best capability first) for auto-selecting on startup
  /// when multiple models are installed.
  static const List<EdgeAiModelPreset> qualityRanked = <EdgeAiModelPreset>[
    gemma4E2bLiteRt,
    qwen3Quality,
    smolLm2,
    llama32,
    gemma3,
    qwen3Fast,
    smolLm2Mini,
  ];
}

/// Manages checking and downloading local GGUF models via `flutter_edge_ai`.
class EdgeAiModelManager {
  const EdgeAiModelManager();

  Future<bool> isInstalled(EdgeAiModelPreset preset) async {
    if (kIsWeb) return false;
    return FlutterEdgeAi.isModelInstalled(preset.id);
  }

  /// Returns the highest-quality installed LLM preset, or `null` if none.
  Future<EdgeAiModelPreset?> bestInstalledModel() async {
    if (kIsWeb) return null;
    for (final preset in EdgeAiModelPreset.qualityRanked) {
      try {
        if (await isInstalled(preset)) return preset;
      } catch (_) {
        // Ignore unavailable runtime checks in tests/unsupported platforms.
      }
    }
    return null;
  }

  Future<void> install(
    EdgeAiModelPreset preset, {
    void Function(int progressPercent)? onProgress,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'On-device AI model downloads are available on mobile & desktop apps.',
      );
    }
    var installer = FlutterEdgeAi.installModel(
      modelType: preset.modelType,
      fileType: preset.fileType,
    ).fromNetwork(preset.url);

    if (onProgress != null) {
      installer = installer.withProgress(onProgress);
    }

    await installer.install();
  }

  Future<void> uninstall(EdgeAiModelPreset preset) async {
    if (kIsWeb) return;
    await FlutterEdgeAi.uninstallModel(preset.id);
  }

  /// Checks whether an ungated EmbeddingGemma GGUF embedder is installed.
  Future<bool> isEmbedderInstalled(EdgeAiEmbedderPreset preset) async {
    if (kIsWeb) return false;
    return FlutterEdgeAi.isModelInstalled(preset.id);
  }

  /// Downloads & activates an EmbeddingGemma GGUF embedder via `LlamaEmbeddingBackend`.
  Future<void> installEmbedder(
    EdgeAiEmbedderPreset preset, {
    void Function(int progressPercent)? onProgress,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'On-device embedding models are available on mobile & desktop apps.',
      );
    }
    var installer = FlutterEdgeAi.installEmbedder().modelFromNetwork(
      preset.url,
    );
    if (onProgress != null) {
      installer = installer.withModelProgress(onProgress);
    }
    await installer.install();
  }

  Future<void> uninstallEmbedder(EdgeAiEmbedderPreset preset) async {
    if (kIsWeb) return;
    try {
      await FlutterEdgeAi.uninstallEmbedder();
    } catch (_) {
      // Active embedder may already be unset; try removing preset file below.
    }
    if (await isEmbedderInstalled(preset)) {
      await FlutterEdgeAi.uninstallModel(preset.id);
    }
  }
}

/// Metadata for open, ungated EmbeddingGemma GGUF text embedding models.
class EdgeAiEmbedderPreset {
  const EdgeAiEmbedderPreset({
    required this.id,
    required this.displayName,
    required this.description,
    required this.url,
    required this.approximateSize,
    this.dimensions = 768,
  });

  final String id;
  final String displayName;
  final String description;
  final String url;
  final String approximateSize;
  final int dimensions;

  static const EdgeAiEmbedderPreset embeddingGemmaQ4 = EdgeAiEmbedderPreset(
    id: 'embeddinggemma-2-UD-Q4_K_XL.gguf',
    displayName: 'EmbeddingGemma 2 (Q4_K_XL, Light)',
    description:
        'Open ungated EmbeddingGemma 2 (EN/HI/SA). Enables live hybrid vector search.',
    url:
        'https://huggingface.co/unsloth/embeddinggemma-2-GGUF/resolve/main/embeddinggemma-2-UD-Q4_K_XL.gguf',
    approximateSize: '~210 MB',
  );

  static const EdgeAiEmbedderPreset embeddingGemmaQ8 = EdgeAiEmbedderPreset(
    id: 'embeddinggemma-2-Q8_0.gguf',
    displayName: 'EmbeddingGemma 2 (Q8_0, Official)',
    description:
        'Qualified mean-pooled EmbeddingGemma 2 (ggml-org, EN/HI/SA) for live hybrid RAG.',
    url:
        'https://huggingface.co/ggml-org/embeddinggemma-2-GGUF/resolve/main/embeddinggemma-2-Q8_0.gguf',
    approximateSize: '~310 MB',
  );

  static const List<EdgeAiEmbedderPreset> presets = <EdgeAiEmbedderPreset>[
    embeddingGemmaQ8,
    embeddingGemmaQ4,
  ];
}
