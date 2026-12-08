import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../data/recipe.dart';
import '../../ui/kitchen_ui.dart';

class MediaGallery extends StatefulWidget {
  const MediaGallery(this.recipe, {super.key});
  final Recipe recipe;
  @override
  State<MediaGallery> createState() => _GalleryState();
}

class _GalleryState extends State<MediaGallery> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final item = widget.recipe.media[index],
        file = KitchenScope.of(context).mediaFile(item);
    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: item.video
                    ? RecipeVideo(file, key: ValueKey(item.fileName))
                    : InteractiveViewer(
                        key: ValueKey(item.fileName),
                        child: Image.file(
                          file,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const Text('Photo unavailable'),
                        ),
                      ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: 'Previous attachment',
                  onPressed: index == 0 ? null : () => setState(() => index--),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('${index + 1} / ${widget.recipe.media.length}'),
                IconButton(
                  tooltip: 'Next attachment',
                  onPressed: index == widget.recipe.media.length - 1
                      ? null
                      : () => setState(() => index++),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeVideo extends StatefulWidget {
  const RecipeVideo(this.file, {super.key});
  final File file;
  @override
  State<RecipeVideo> createState() => _VideoState();
}

class _VideoState extends State<RecipeVideo> {
  late final player = VideoPlayerController.file(widget.file);
  late final ready = player.initialize();
  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: ready,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const Text('Could not play this video.');
      if (snapshot.connectionState != ConnectionState.done) {
        return const CircularProgressIndicator();
      }
      return ValueListenableBuilder(
        valueListenable: player,
        builder: (_, state, _) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: AspectRatio(
                aspectRatio: state.aspectRatio,
                child: VideoPlayer(player),
              ),
            ),
            VideoProgressIndicator(player, allowScrubbing: true),
            IconButton(
              tooltip: state.isPlaying ? 'Pause' : 'Play',
              icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: () {
                if (state.isPlaying) {
                  player.pause();
                } else {
                  player.play();
                }
              },
            ),
          ],
        ),
      );
    },
  );
}
