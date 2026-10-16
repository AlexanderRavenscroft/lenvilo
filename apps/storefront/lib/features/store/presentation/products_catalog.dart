import 'package:storefront/features/store/presentation/models/brand_model.dart';
import 'package:storefront/features/store/presentation/models/product_model.dart';

const _nikeBrand = BrandModel(
  name: 'Nike',
  logoUrl: 'https://www.google.com/s2/favicons?domain=nike.com&sz=128',
  isVerified: true,
);

const _zaraBrand = BrandModel(
  name: 'Zara',
  logoUrl: 'https://www.google.com/s2/favicons?domain=zara.com&sz=128',
  isVerified: true,
);

const _lenviloBrand = BrandModel(
  name: 'Lenvilo',
  logoUrl: 'https://placehold.co/96x96/2856C8/FFFFFF/png?text=L',
);

const productsCatalog = <ProductModel>[
  ProductModel(
    id: 'nike-sneakers',
    name: 'Red Nike sports shoes',
    brand: _nikeBrand,
    imageUrls: [
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1600185365926-3a2ce3cdb9eb?auto=format&fit=crop&w=1000&q=80',
    ],
    description:
        'Bring a little energy to your everyday rotation with these red sports shoes. '
        'A lightweight upper and a soft, cushioned footbed keep every step comfortable, '
        'while the textured outsole adds dependable grip. The lace-up design lets you '
        'adjust the fit for morning walks, busy afternoons, and relaxed weekends. '
        'Pair them with your favorite joggers or everyday denim.',
    price: 90,
    originalPrice: 120,
  ),
  ProductModel(
    id: 'zara-tshirt',
    name: 'Everyday cotton T-shirt',
    brand: _zaraBrand,
    imageUrls: [
      'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1503341504253-dff4815485f1?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?auto=format&fit=crop&w=1000&q=80',
    ],
    description:
        'An easy essential made for everyday wear. This soft cotton T-shirt '
        'has a classic crew neck, short sleeves, and a relaxed shape that layers '
        'comfortably under a jacket. Wear it with jeans, shorts, or your favorite '
        'lounge trousers. Machine wash on a gentle cycle and reshape while damp '
        'to keep it looking its best.',
    price: 30,
    originalPrice: 35,
  ),
  ProductModel(
    id: 'lenvilo-jacket',
    name: 'Classic zip jacket',
    brand: _lenviloBrand,
    imageUrls: [
      'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1544022613-e87ca75a784a?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=1000&q=80',
    ],
    description:
        'Finish your look with a classic zip jacket. A structured shape, '
        'smooth lining, and practical pockets make it an easy choice for cooler '
        'days. The full-length zip lets you wear it open over a T-shirt or closed '
        'for a little extra warmth. Designed for a regular fit with enough room '
        'for a light layer underneath. Wipe clean with a soft, damp cloth.',
    price: 80,
    originalPrice: 120,
  ),
  ProductModel(
    id: 'lenvilo-headphones',
    name: 'Over-ear wireless headphones',
    brand: _lenviloBrand,
    imageUrls: [
      'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1546435770-a3e426bf472b?auto=format&fit=crop&w=1000&q=80',
      'https://images.unsplash.com/photo-1484704849700-f032a568e944?auto=format&fit=crop&w=1000&q=80',
    ],
    description:
        'Settle into your favorite playlists with comfortable over-ear '
        'headphones. Soft ear cushions and an adjustable headband make them easy '
        'to wear during a commute, a study session, or a quiet evening at home. '
        'Wireless connectivity keeps your setup simple, and the lightweight design '
        'packs easily into your everyday bag. Includes a charging cable and a soft '
        'storage pouch.',
    price: 149,
  ),
];
