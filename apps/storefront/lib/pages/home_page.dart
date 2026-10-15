import 'package:flutter/material.dart';
import 'package:storefront/shared/widgets/slideshow.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Home',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: const SingleChildScrollView(
        child: Slideshow(
          height: 200,
          slides: [
            SlideshowSlide(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1441986300917-64674bd600d8?auto=format&fit=crop&w=1200&q=80',
              ),
              title: 'Discover your next favorite',
              description:
                  'Fresh finds and everyday essentials, all in one place.',
            ),
            SlideshowSlide(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1200&q=80',
              ),
              title: 'Step into something new',
              description: 'Find a fresh pair for wherever the day takes you.',
            ),
            SlideshowSlide(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1200&q=80',
              ),
              title: 'Make every day sound better',
              description:
                  'Turn up your favorite playlists with our latest picks.',
            ),
            SlideshowSlide(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=1200&q=80',
              ),
              title: 'A little detail, a big difference',
              description:
                  'Finish your look with timeless everyday accessories.',
            ),
          ],
        ),
      ),
    );
  }
}
