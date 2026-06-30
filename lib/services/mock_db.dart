final List<Map<String, String>> mockCustomers = [
  {
    'name': 'ABC Engineering College',
    'initials': 'AE',
    'category': 'College',
    'phone': '+91 98765 43210',
    'email': 'contact@abc.edu',
    'ordersCount': '12 Orders',
    'activeOrders': '0',
    'totalBilling': '₹1,80,000000000',
    'address': 'NH-47, Avinashi Road, Civil Aerodrome Post',
    'location': 'Coimbatore, Tamil Nadu',
    'comments':
        'Spoke with dean today;Sent brochure proposal yesterday;Agreed on standard rates',
  },
  {
    'name': 'Sri Krishna Hospital',
    'initials': 'SK',
    'category': 'Hospital',
    'phone': '+91 94432 10987',
    'email': 'info@srikrishna.org',
    'ordersCount': '4 Orders',
    'activeOrders': '0',
    'totalBilling': '₹48,000',
    'address': '102, Trichy Road, Ramanathapuram',
    'location': 'Coimbatore, Tamil Nadu',
    'comments':
        'Requested price quote for banners;Awaiting response from purchasing department',
  },
  {
    'name': 'Vignesh School',
    'initials': 'VS',
    'category': 'School',
    'phone': '+91 95001 23456',
    'email': 'admin@vignesh.edu',
    'ordersCount': '8 Orders',
    'activeOrders': '0',
    'totalBilling': '₹62,000',
    'address': 'Mettupalayam Road, Kavundampalayam',
    'location': 'Coimbatore, Tamil Nadu',
    'comments':
        'Completed previous uniform branding work;Payment received in full',
  },
  {
    'name': 'Kova Brands',
    'initials': 'KB',
    'category': 'Corporate',
    'phone': '+91 99944 55667',
    'email': 'marketing@kova.com',
    'ordersCount': '15 Orders',
    'activeOrders': '3',
    'totalBilling': '₹2,50,000',
    'address': 'TIDEL Park, Phase-I, Vilankurichi Road',
    'location': 'Coimbatore, Tamil Nadu',
    'comments':
        'Negotiating new campaign pricing;Requires urgent deliverable by Friday',
  },
  {
    'name': 'Sun Retailers',
    'initials': 'SR',
    'category': 'Retail',
    'phone': '+91 91234 56789',
    'email': 'orders@sunretail.in',
    'ordersCount': '3 Orders',
    'activeOrders': '1',
    'totalBilling': '₹18,000',
    'address': 'Cross Cut Road, Gandhipuram',
    'location': 'Coimbatore, Tamil Nadu',
    'comments': 'Regular walk-in customer;Preferred design samples shared',
  },
];

final List<Map<String, String>> mockOrders = [
  {
    'id': 'ORD-1092',
    'clientName': 'ABC Engineering College',
    'product': 'Flyer Printing & Distribution',
    'qty': '10000',
    'amount': '₹1,80,000',
    'date': '24 Jun 2026',
    'status': 'Initiated',
    'location': 'Coimbatore, Tamil Nadu',
    'comments': 'Design proposal sent;Awaiting validation',
    'images':
        'https://images.unsplash.com/photo-1626785774573-4b799315345d?w=400&auto=format&fit=crop&q=60',
    'size': '2x3(24x36)',
  },
  {
    'id': 'ORD-1093',
    'clientName': 'Kova Brands',
    'product': 'T-Shirt Branding',
    'qty': '150',
    'amount': '₹45,000',
    'date': '22 Jun 2026',
    'status': 'Designing',
    'location': 'TIDEL Park, Coimbatore',
    'comments': 'Logo size confirmed;Slices generated',
    'images':
        'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=400&auto=format&fit=crop&q=60',
    'size': '1.5x2(24x18)',
  },
  {
    'id': 'ORD-1094',
    'clientName': 'Sri Krishna Hospital',
    'product': 'Flex Banners',
    'qty': '20',
    'amount': '₹12,000',
    'date': '20 Jun 2026',
    'status': 'Delivered',
    'location': 'Ramanathapuram, Coimbatore',
    'comments': 'Banners delivered to gate 3',
    'images':
        'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=400&auto=format&fit=crop&q=60',
    'size': '2x4',
  },
  {
    'id': 'ORD-1095',
    'clientName': 'Vignesh School',
    'product': 'Brochure Design',
    'qty': '1',
    'amount': '₹5,000',
    'date': '18 Jun 2026',
    'status': 'Paid',
    'location': 'Kavundampalayam, Coimbatore',
    'comments': 'Payment received via UPI',
    'images':
        'https://images.unsplash.com/photo-1531403009284-440f080d1e12?w=400&auto=format&fit=crop&q=60',
    'size': '1x1',
  },
  {
    'id': 'ORD-1096',
    'clientName': 'Sun Retailers',
    'product': 'LED Signboard',
    'qty': '1',
    'amount': '₹18,000',
    'date': '15 Jun 2026',
    'status': 'Printing',
    'location': 'Gandhipuram, Coimbatore',
    'comments': 'LED modules tested;Frames in assembly',
    'images':
        'https://images.unsplash.com/photo-1542744094-3a31f103e35f?w=400&auto=format&fit=crop&q=60',
    'size': '2x2 (Square)',
  },
];

// Helper to dynamically get projects/portfolio items from orders that have images
List<Map<String, String>> getPortfolioProjects() {
  final List<Map<String, String>> projects = [];

  for (final order in mockOrders) {
    final imagesStr = order['images'] ?? '';
    if (imagesStr.isNotEmpty) {
      final product = order['product']!.toLowerCase();
      String tag = 'Signboard';
      if (product.contains('flyer')) {
        tag = 'Flyer';
      } else if (product.contains('t-shirt') ||
          product.contains('clothing') ||
          product.contains('brand')) {
        tag = 'Clothing';
      } else if (product.contains('brochure')) {
        tag = 'Brochure';
      } else if (product.contains('board') || product.contains('sunpack')) {
        tag = 'Sunpack Sign';
      }

      projects.add({
        'id': 'PRJ-${order['id']}',
        'customer': order['clientName']!,
        'product': order['product']!,
        'date': order['date']!,
        'tag': tag,
        'description':
            order['comments'] ??
            'Design showcase for ${order['clientName']} ${order['product']}.',
        'images': imagesStr,
      });
    }
  }

  return projects;
}
