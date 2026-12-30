import '../models/aevum_models.dart';

// Clearly labelled sample data for development preview only.
const List<Vendor> kSampleVendors = [
  Vendor(
    id: 'v-sri-ganesh-hotel',
    businessName: 'Sri Ganesh Hotel',
    category: 'Sweets & Desserts',
    city: 'Hyderabad',
    location: 'Banjara Hills, Hyderabad',
    description:
        'Signature heritage sweets, artisanal desserts, and grand floral stage hospitality for luxury celebrations.',
    verified: true,
    rating: 4.8,
    reviewCount: 1200,
    startingPrice: 45000,
    feeRatePercent: 5,
    unavailableDates: ['2027-02-14'],
  ),
  Vendor(
    id: 'v-atelier-verve',
    businessName: 'Atelier Verve Decor',
    category: 'Decoration',
    city: 'Hyderabad',
    location: 'Banjara Hills, Hyderabad',
    description:
        'Architectural floral installations, contemporary wedding mandaps, and silk-draped reception pavilions.',
    verified: true,
    rating: 4.9,
    reviewCount: 48,
    startingPrice: 125000,
    feeRatePercent: 5,
    unavailableDates: ['2027-01-16', '2027-02-14'],
  ),
  Vendor(
    id: 'v-meridian-stage',
    businessName: 'Meridian Stage & Production',
    category: 'Stage Production',
    city: 'Bengaluru',
    location: 'Indiranagar, Bengaluru',
    description:
        'Curved velvet backdrops, reflective runways, pin-spot theatrical lighting, and integrated sound engineering.',
    verified: true,
    rating: 4.8,
    reviewCount: 36,
    startingPrice: 95000,
    feeRatePercent: 5,
    unavailableDates: ['2027-01-19'],
  ),
  Vendor(
    id: 'v-lumiere-frames',
    businessName: 'Lumiere Editorial Frames',
    category: 'Photography',
    city: 'Mumbai',
    location: 'Bandra West, Mumbai',
    description:
        'Documentary-style photography and cinema-grade wedding films with natural colour grading.',
    verified: true,
    rating: 4.9,
    reviewCount: 62,
    startingPrice: 80000,
    feeRatePercent: 5,
    unavailableDates: ['2027-02-14'],
  ),
  Vendor(
    id: 'v-saffron-table',
    businessName: 'The Saffron Table Catering',
    category: 'Catering',
    city: 'Hyderabad',
    location: 'Jubilee Hills, Hyderabad',
    description:
        'Multi-cuisine plated banquets styled with crisp ivory linen and brushed rose-gold flatware.',
    verified: true,
    rating: 4.8,
    reviewCount: 41,
    startingPrice: 1450,
    feeRatePercent: 7,
  ),
  Vendor(
    id: 'v-maison-sucre',
    businessName: 'Maison Sucre Patisserie',
    category: 'Cakes & Bakeries',
    city: 'Bengaluru',
    location: 'Koramangala, Bengaluru',
    description:
        'Sculptural tiered celebration cakes with handmade sugar florals and subtle edible rose-gold leaf.',
    verified: true,
    rating: 4.9,
    reviewCount: 29,
    startingPrice: 14500,
    feeRatePercent: 5,
  ),
];

const List<PromotionOffer> kSampleOffers = [
  PromotionOffer(
    code: 'AEVUMFIRST',
    title: '₹7,500 First Booking Credit',
    terms: 'Valid once per new customer on approved quotations totaling ₹1,00,000 or more.',
    validUntil: '2027-03-31',
  ),
  PromotionOffer(
    code: 'BUNDLE5',
    title: '5% Multi-Service Event Bundle',
    terms: 'Applies when combining two or more services inside one custom package request.',
    validUntil: '2027-06-30',
  ),
];
