import 'dart:convert';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../models/game.dart';
import '../services/auth_service.dart';
import '../services/games_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/game_cover_banner.dart';
import 'game_detail.dart';
import 'game_form1.dart';
import 'login.dart';

class HomeCatalogScreen extends StatefulWidget {
  const HomeCatalogScreen({super.key});

  @override
  State<HomeCatalogScreen> createState() => _HomeCatalogScreenState();
}

class _HomeCatalogScreenState extends State<HomeCatalogScreen> {
  final _gamesService = GamesService();
  final _authService = AuthService();
  String _searchQuery = '';

  List<Game> _filterGames(List<Game> games) {
    if (_searchQuery.isEmpty) return games;
    final q = _searchQuery.toLowerCase();
    return games
        .where((g) =>
            g.title.toLowerCase().contains(q) ||
            g.genre.toLowerCase().contains(q) ||
            g.platform.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _createGame() async {
    final createdGame = await Navigator.push<Game>(
      context,
      MaterialPageRoute(builder: (_) => const GameFormStep1Screen()),
    );

    if (createdGame != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.success,
          content: Text('Jogo cadastrado com sucesso!'),
        ),
      );
    }
  }

  Future<void> _openGameDetails(Game game) async {
    final actionResult = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => GameDetailScreen(game: game)),
    );

    if (!mounted) return;
    if (actionResult == 'deleted') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.danger,
          content: Text('Jogo excluído do catálogo.'),
        ),
      );
    } else if (actionResult == 'updated') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.success,
          content: Text('Dados do jogo atualizados!'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    await _authService.sair();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Uint8List? _resolveGameBytes(Game game) {
    if (game.imageBytes != null && game.imageBytes!.isNotEmpty) {
      return game.imageBytes;
    }

    final rawBase64 = (game as dynamic).imageBase64;
    if (rawBase64 is String && rawBase64.isNotEmpty) {
      try {
        return base64Decode(rawBase64);
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  Widget _buildCardCover(Game game) {
    final bytes = _resolveGameBytes(game);
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => GameCoverBanner(
          label: game.imageLabel,
          height: 150,
        ),
      );
    }

    if (game.imageUrl != null && game.imageUrl!.isNotEmpty) {
      return Image.network(
        game.imageUrl!,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => GameCoverBanner(
          label: game.imageLabel,
          height: 150,
        ),
      );
    }

    return GameCoverBanner(
      label: game.imageLabel,
      height: 150,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Sair',
          icon: const Icon(Icons.logout_rounded, size: 28),
          onPressed: _logout,
        ),
        title: const Text(
          'CATÁLOGO DE JOGOS',
          style: TextStyle(fontSize: 26, letterSpacing: 1.2),
        ),
        centerTitle: true,
      ),
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: 'Consultar jogo por nome, gênero ou plataforma...',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.6),
                      fontSize: 16,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.accentSecondary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Game>>(
                  stream: _gamesService.streamJogos(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            'Erro ao carregar jogos: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      );
                    }

                    final allGames = snapshot.data ?? [];
                    final gamesToDisplay = _filterGames(allGames);

                    if (gamesToDisplay.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.sports_esports_outlined,
                                size: 72,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                allGames.isEmpty
                                    ? 'Nenhum jogo cadastrado ainda.\nToque no botão "+" abaixo para adicionar o primeiro!'
                                    : 'Nenhum jogo encontrado para essa busca.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 21,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: gamesToDisplay.length,
                      itemBuilder: (context, index) {
                        final game = gamesToDisplay[index];
                        return GestureDetector(
                          onTap: () => _openGameDetails(game),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                  child: _buildCardCover(game),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              game.title,
                                              style: const TextStyle(
                                                fontSize: 23,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              '${game.genre} • ${game.platform}',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 30,
                                        color: AppColors.accentSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Cadastrar novo jogo',
        onPressed: _createGame,
        backgroundColor: AppColors.accentPrimary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded, size: 34),
      ),
    );
  }
}