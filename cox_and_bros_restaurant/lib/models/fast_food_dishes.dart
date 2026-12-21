class DishOptionGroup {
  final String title;
  final List<DishOption> options;
  const DishOptionGroup({required this.title, required this.options});
}

class DishOption {
  final String label;
  final int extraPriceCfa;
  const DishOption({required this.label, this.extraPriceCfa = 0});
}

class FastDish {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final int priceCfa;
  final String imageAsset;
  final String badge;
  final List<DishOptionGroup> optionGroups;

  const FastDish({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.priceCfa,
    required this.imageAsset,
    this.badge = '',
    this.optionGroups = const [],
  });
}

class FastFoodDishes {
  FastFoodDishes._();

  static List<FastDish> byCategory(String categoryId) =>
      all.where((d) => d.categoryId == categoryId).toList();

  static const List<FastDish> all = [
    // 1. BURGERS (4)
    FastDish(
      id: 'burgers_cheeseburger_classique',
      categoryId: 'burgers',
      name: 'Cheeseburger classique',
      description: 'Pain sésame, steak haché, cheddar, laitue et tomate.',
      priceCfa: 3000,
      imageAsset: 'assets/fast_food_catalog/burgers_cheeseburger_classique.jpg',
      badge: 'Best-seller',
      optionGroups: [
        DishOptionGroup(
          title: 'Taille',
          options: [
            DishOption(label: 'Normal'),
            DishOption(label: 'Double steak', extraPriceCfa: 1000),
          ],
        ),
        DishOptionGroup(
          title: 'Sauce',
          options: [
            DishOption(label: 'Ketchup'),
            DishOption(label: 'Mayonnaise'),
            DishOption(label: 'BBQ', extraPriceCfa: 200),
          ],
        ),
      ],
    ),
    FastDish(
      id: 'burgers_burger_poulet_croustillant',
      categoryId: 'burgers',
      name: 'Burger au poulet croustillant',
      description: 'Filet de poulet pané croustillant, laitue, mayo.',
      priceCfa: 3200,
      imageAsset:
          'assets/fast_food_catalog/burgers_burger_poulet_croustillant.jpg',
      badge: 'Populaire',
    ),
    FastDish(
      id: 'burgers_double_burger_avec_fromage',
      categoryId: 'burgers',
      name: 'Double burger avec fromage',
      description: 'Double cheeseburger, oignons rouges, laitue et tomate.',
      priceCfa: 4000,
      imageAsset:
          'assets/fast_food_catalog/burgers_double_burger_avec_fromage.jpg',
    ),
    FastDish(
      id: 'burgers_burger_vegetarien',
      categoryId: 'burgers',
      name: 'Burger végétarien',
      description: 'Galette végétarienne, fromage fondu et laitue croquante.',
      priceCfa: 2800,
      imageAsset: 'assets/fast_food_catalog/burgers_burger_vegetarien.jpg',
    ),

    // 2. SHAWARMAS (4)
    FastDish(
      id: 'shawarmas_boeuf_a_la_broche',
      categoryId: 'shawarmas',
      name: 'Shawarma de bœuf à la broche',
      description: 'Bœuf mariné rôti à la broche, crudités et sauce.',
      priceCfa: 3000,
      imageAsset: 'assets/fast_food_catalog/shawarmas_boeuf_a_la_broche.jpg',
      badge: 'Signature',
    ),
    FastDish(
      id: 'shawarmas_wrap_falafel_legumes',
      categoryId: 'shawarmas',
      name: 'Wrap au falafel et légumes',
      description: 'Falafels croustillants, légumes frais et sauce.',
      priceCfa: 2500,
      imageAsset: 'assets/fast_food_catalog/shawarmas_wrap_falafel_legumes.jpg',
    ),
    FastDish(
      id: 'shawarmas_shawarma_a_emporter_garnitures',
      categoryId: 'shawarmas',
      name: 'Shawarma à emporter avec garnitures',
      description: 'Formule à emporter avec garnitures et sauces.',
      priceCfa: 3200,
      imageAsset: 'assets/fast_food_catalog/shawarmas_shawarma_a_emporter_garnitures.jpg',
    ),
    FastDish(
      id: 'shawarmas_poulet_tenu_en_main',
      categoryId: 'shawarmas',
      name: 'Shawarma au poulet',
      description: 'Poulet mariné, légumes frais, sauce à l\'ail.',
      priceCfa: 2600,
      imageAsset: 'assets/fast_food_catalog/shawarmas_poulet_tenu_en_main.jpg',
    ),

    // 3. TACOS (4)
    FastDish(
      id: 'tacos_au_boeuf',
      categoryId: 'tacos',
      name: 'Tacos au bœuf',
      description: 'Steak de bœuf, coriandre fraîche, oignons.',
      priceCfa: 2800,
      imageAsset: 'assets/fast_food_catalog/tacos_au_boeuf.jpg',
    ),
    FastDish(
      id: 'tacos_au_poulet',
      categoryId: 'tacos',
      name: 'Tacos au poulet',
      description: 'Poulet grillé, salsa et citron vert.',
      priceCfa: 2500,
      imageAsset: 'assets/fast_food_catalog/tacos_au_poulet.jpg',
      badge: 'Populaire',
    ),
    FastDish(
      id: 'tacos_au_poisson',
      categoryId: 'tacos',
      name: 'Tacos au poisson',
      description: 'Poisson pané, coriandre, oignons marinés et sauces.',
      priceCfa: 3000,
      imageAsset: 'assets/fast_food_catalog/tacos_au_poisson.jpg',
    ),
    FastDish(
      id: 'tacos_vegetariens',
      categoryId: 'tacos',
      name: 'Tacos végétariens',
      description: 'Légumes grillés, haricots et fromage.',
      priceCfa: 2300,
      imageAsset: 'assets/fast_food_catalog/tacos_vegetariens.jpg',
    ),

    // 4. HOT-DOGS (4)
    FastDish(
      id: 'hotdogs_classique_moutarde_ketchup',
      categoryId: 'hotdogs',
      name: 'Hot-dog classique moutarde ketchup',
      description: 'Saucisse grillée, moutarde et ketchup.',
      priceCfa: 2000,
      imageAsset:
          'assets/fast_food_catalog/hotdogs_classique_moutarde_ketchup.jpg',
    ),
    FastDish(
      id: 'hotdogs_chili_fromage',
      categoryId: 'hotdogs',
      name: 'Hot-dog chili et fromage',
      description: 'Saucisse nappée de chili et fromage fondu.',
      priceCfa: 2500,
      imageAsset: 'assets/fast_food_catalog/hotdogs_chili_fromage.jpg',
    ),
    FastDish(
      id: 'hotdogs_relish_ketchup',
      categoryId: 'hotdogs',
      name: 'Hot-dog relish et ketchup',
      description: 'Relish maison, ketchup et saucisse fumée.',
      priceCfa: 2200,
      imageAsset: 'assets/fast_food_catalog/hotdogs_relish_ketchup.jpg',
    ),
    FastDish(
      id: 'hotdogs_oignons_croustillants',
      categoryId: 'hotdogs',
      name: 'Hot-dog aux oignons croustillants',
      description: 'Oignons frits croustillants, sauce et chips.',
      priceCfa: 2400,
      imageAsset: 'assets/fast_food_catalog/hotdogs_oignons_croustillants.jpg',
    ),

    // 5. SALADES (4)
    FastDish(
      id: 'salads_salade_cesar_au_poulet',
      categoryId: 'salads',
      name: 'Salade César au poulet',
      description: 'Poulet grillé, parmesan, croûtons, sauce César.',
      priceCfa: 3000,
      imageAsset: 'assets/fast_food_catalog/salads_salade_cesar_au_poulet.jpg',
      badge: 'Frais',
    ),
    FastDish(
      id: 'salads_salade_grecque_feta_olives',
      categoryId: 'salads',
      name: 'Salade grecque feta olives',
      description: 'Feta, olives noires, concombre et tomates.',
      priceCfa: 2800,
      imageAsset:
          'assets/fast_food_catalog/salads_salade_grecque_feta_olives.jpg',
    ),
    FastDish(
      id: 'salads_salade_cobb_composee',
      categoryId: 'salads',
      name: 'Salade Cobb composée',
      description: 'Poulet, œuf, bacon, fromage et légumes.',
      priceCfa: 3200,
      imageAsset: 'assets/fast_food_catalog/salads_salade_cobb_composee.jpg',
    ),
    FastDish(
      id: 'salads_salade_vegetarienne_avocat',
      categoryId: 'salads',
      name: 'Salade végétarienne avocat',
      description: 'Avocat, épinards frais et herbes.',
      priceCfa: 2500,
      imageAsset:
          'assets/fast_food_catalog/salads_salade_vegetarienne_avocat.jpg',
    ),

    // 6. FRITES (4)
    FastDish(
      id: 'fries_frites_fines_classiques',
      categoryId: 'fries',
      name: 'Frites fines classiques',
      description: 'Frites fines croustillantes, sel fin.',
      priceCfa: 1500,
      imageAsset: 'assets/fast_food_catalog/fries_frites_fines_classiques.jpg',
      badge: 'Top',
    ),
    FastDish(
      id: 'fries_frites_ondulees',
      categoryId: 'fries',
      name: 'Frites ondulées',
      description: 'Frites ondulées servies avec ketchup.',
      priceCfa: 1600,
      imageAsset: 'assets/fast_food_catalog/fries_frites_ondulees.jpg',
    ),
    FastDish(
      id: 'fries_frites_chargees_fromage_garnitures',
      categoryId: 'fries',
      name: 'Frites chargées fromage et garnitures',
      description: 'Sauces fromagères, herbes et garnitures.',
      priceCfa: 2200,
      imageAsset: 'assets/fast_food_catalog/fries_frites_chargees_fromage_garnitures.jpg',
    ),
    FastDish(
      id: 'fries_frites_patate_douce',
      categoryId: 'fries',
      name: 'Frites de patate douce',
      description: 'Patate douce croustillante en panier.',
      priceCfa: 2000,
      imageAsset: 'assets/fast_food_catalog/fries_frites_patate_douce.jpg',
    ),

    // 7. PIZZAS (4)
    FastDish(
      id: 'pizza_margherita',
      categoryId: 'pizzas',
      name: 'Pizza Margherita',
      description: 'Basilic frais, mozzarella et sauce tomate.',
      priceCfa: 4000,
      imageAsset: 'assets/fast_food_catalog/pizza_margherita.jpg',
    ),
    FastDish(
      id: 'pizza_pepperoni',
      categoryId: 'pizzas',
      name: 'Pizza pepperoni',
      description: 'Pepperoni épicé et fromage fondant.',
      priceCfa: 6000,
      imageAsset: 'assets/fast_food_catalog/pizza_pepperoni.jpg',
      badge: 'Best-seller',
    ),
    FastDish(
      id: 'pizza_vegetarienne',
      categoryId: 'pizzas',
      name: 'Pizza végétarienne',
      description: 'Feta, olives et légumes de saison.',
      priceCfa: 5000,
      imageAsset: 'assets/fast_food_catalog/pizza_vegetarienne.jpg',
    ),
    FastDish(
      id: 'pizza_garnie_viande_fromage',
      categoryId: 'pizzas',
      name: 'Pizza garnie viande et fromage',
      description: 'Saucisse, fromage, maïs et herbes.',
      priceCfa: 6500,
      imageAsset: 'assets/fast_food_catalog/pizza_garnie_viande_fromage.jpg',
    ),

    // 8. SANDWICHS (4)
    FastDish(
      id: 'sandwiches_club_sandwich_au_poulet',
      categoryId: 'sandwiches',
      name: 'Club sandwich classique',
      description: 'Club sandwich à étages servi avec frites.',
      priceCfa: 3000,
      imageAsset:
          'assets/fast_food_catalog/sandwiches_club_sandwich_au_poulet.jpg',
    ),
    FastDish(
      id: 'sandwiches_sandwich_grilled_cheese',
      categoryId: 'sandwiches',
      name: 'Sandwich grilled cheese',
      description: 'Pain grillé et fromage fondu coulant.',
      priceCfa: 2200,
      imageAsset:
          'assets/fast_food_catalog/sandwiches_sandwich_grilled_cheese.jpg',
    ),
    FastDish(
      id: 'sandwiches_sandwich_au_thon',
      categoryId: 'sandwiches',
      name: 'Sandwich au thon',
      description: 'Thon frais, légumes et pain rustique.',
      priceCfa: 2500,
      imageAsset: 'assets/fast_food_catalog/sandwiches_sandwich_au_thon.jpg',
    ),
    FastDish(
      id: 'sandwiches_sandwich_poulet_croustillant',
      categoryId: 'sandwiches',
      name: 'Sandwich poulet croustillant',
      description: 'Poulet croustillant et frites dorées.',
      priceCfa: 3200,
      imageAsset: 'assets/fast_food_catalog/sandwiches_sandwich_poulet_croustillant.jpg',
    ),

    // 9. WRAPS (4)
    FastDish(
      id: 'wraps_wrap_poulet_legumes',
      categoryId: 'wraps',
      name: 'Wrap au poulet et légumes',
      description: 'Tortilla, poulet, laitue et légumes frais.',
      priceCfa: 2800,
      imageAsset: 'assets/fast_food_catalog/wraps_wrap_poulet_legumes.jpg',
      badge: 'Léger',
    ),
    FastDish(
      id: 'wraps_wrap_falafel_vegetarien',
      categoryId: 'wraps',
      name: 'Wrap falafel végétarien',
      description: 'Falafel croustillant, légumes et sauce.',
      priceCfa: 2500,
      imageAsset: 'assets/fast_food_catalog/wraps_wrap_falafel_vegetarien.jpg',
    ),
    FastDish(
      id: 'wraps_wrap_boeuf_grille',
      categoryId: 'wraps',
      name: 'Wrap bœuf grillé',
      description: 'Steak grillé, épinards et légumes croquants.',
      priceCfa: 3200,
      imageAsset: 'assets/fast_food_catalog/wraps_wrap_boeuf_grille.jpg',
    ),
    FastDish(
      id: 'wraps_wrap_aux_legumes',
      categoryId: 'wraps',
      name: 'Wrap aux légumes',
      description: 'Légumes colorés et sauce fraîche.',
      priceCfa: 2200,
      imageAsset: 'assets/fast_food_catalog/wraps_wrap_aux_legumes.jpg',
    ),

    // 10. NOUILLES (4)
    FastDish(
      id: 'noodles_bol_de_ramen',
      categoryId: 'noodles',
      name: 'Bol de ramen',
      description: 'Nouilles, œuf, verdure et tranches de viande.',
      priceCfa: 3500,
      imageAsset: 'assets/fast_food_catalog/noodles_bol_de_ramen.jpg',
      badge: 'Chaud',
    ),
    FastDish(
      id: 'noodles_nouilles_pad_thai',
      categoryId: 'noodles',
      name: 'Nouilles pad thaï',
      description: 'Pad thaï, pousses de soja, verdure et piment.',
      priceCfa: 3200,
      imageAsset: 'assets/fast_food_catalog/noodles_nouilles_pad_thai.jpg',
    ),
    FastDish(
      id: 'noodles_nouilles_sautees_aux_legumes',
      categoryId: 'noodles',
      name: 'Nouilles sautées aux légumes',
      description: 'Wok de nouilles, champignons et herbes.',
      priceCfa: 2800,
      imageAsset:
          'assets/fast_food_catalog/noodles_nouilles_sautees_aux_legumes.jpg',
    ),
    FastDish(
      id: 'noodles_nouilles_au_boeuf',
      categoryId: 'noodles',
      name: 'Nouilles au bœuf',
      description: 'Soupe de nouilles au bœuf et herbes fraîches.',
      priceCfa: 3800,
      imageAsset: 'assets/fast_food_catalog/noodles_nouilles_au_boeuf.jpg',
    ),

    // 11. DESSERTS (4)
    FastDish(
      id: 'desserts_cheesecake_aux_fruits',
      categoryId: 'desserts',
      name: 'Cheesecake aux fruits',
      description: 'Cheesecake crémeux, framboises et myrtilles.',
      priceCfa: 2000,
      imageAsset: 'assets/fast_food_catalog/desserts_cheesecake_aux_fruits.jpg',
      badge: 'Sucré',
    ),
    FastDish(
      id: 'desserts_brownie_au_chocolat',
      categoryId: 'desserts',
      name: 'Brownie au chocolat',
      description: 'Brownie fondant au chocolat noir.',
      priceCfa: 1800,
      imageAsset: 'assets/fast_food_catalog/desserts_brownie_au_chocolat.jpg',
    ),
    FastDish(
      id: 'desserts_donuts_glaces',
      categoryId: 'desserts',
      name: 'Donuts glacés',
      description: 'Trio de donuts moelleux glacés.',
      priceCfa: 1500,
      imageAsset: 'assets/fast_food_catalog/desserts_donuts_glaces.jpg',
    ),
    FastDish(
      id: 'desserts_churros_avec_chocolat',
      categoryId: 'desserts',
      name: 'Churros avec chocolat',
      description: 'Churros sucrés et sauce chocolat.',
      priceCfa: 2000,
      imageAsset: 'assets/fast_food_catalog/desserts_churros_avec_chocolat.jpg',
    ),

    // 12. BOISSONS (4)
    FastDish(
      id: 'drinks_limonade_fraiche',
      categoryId: 'drinks',
      name: 'Limonade fraîche',
      description: 'Citron pressé, menthe fraîche et glace.',
      priceCfa: 1200,
      imageAsset: 'assets/fast_food_catalog/drinks_limonade_fraiche.jpg',
    ),
    FastDish(
      id: 'drinks_the_glace',
      categoryId: 'drinks',
      name: 'Thé glacé',
      description: 'Thé glacé maison avec glaçons.',
      priceCfa: 1000,
      imageAsset: 'assets/fast_food_catalog/drinks_the_glace.jpg',
    ),
    FastDish(
      id: 'drinks_boisson_petillante_aux_fruits',
      categoryId: 'drinks',
      name: 'Boisson pétillante aux fruits',
      description: 'Eau pétillante, baies fraîches et citron.',
      priceCfa: 1300,
      imageAsset:
          'assets/fast_food_catalog/drinks_boisson_petillante_aux_fruits.jpg',
    ),
    FastDish(
      id: 'drinks_cafe_glace',
      categoryId: 'drinks',
      name: 'Café glacé',
      description: 'Café arabica glacé onctueux.',
      priceCfa: 1500,
      imageAsset: 'assets/fast_food_catalog/drinks_cafe_glace.jpg',
    ),

    // 13. PETITS-DÉJEUNERS (4)
    FastDish(
      id: 'breakfast_pancakes_avec_fruits',
      categoryId: 'breakfast',
      name: 'Pancakes avec fruits',
      description: 'Pancakes moelleux garnis de fruits frais.',
      priceCfa: 2500,
      imageAsset: 'assets/fast_food_catalog/breakfast_pancakes_avec_fruits.jpg',
      badge: 'Matin',
    ),
    FastDish(
      id: 'breakfast_oeufs_et_pain_grille',
      categoryId: 'breakfast',
      name: 'Œufs et pain grillé',
      description: 'Œufs au plat, toast croustillant et café.',
      priceCfa: 2000,
      imageAsset: 'assets/fast_food_catalog/breakfast_oeufs_et_pain_grille.jpg',
    ),
    FastDish(
      id: 'breakfast_gaufres_avec_sirop',
      categoryId: 'breakfast',
      name: 'Gaufres avec sirop',
      description: 'Gaufre belge, beurre et sirop d\'érable.',
      priceCfa: 2200,
      imageAsset: 'assets/fast_food_catalog/breakfast_gaufres_avec_sirop.jpg',
    ),
    FastDish(
      id: 'breakfast_pain_oeuf_au_plat',
      categoryId: 'breakfast',
      name: 'Pain garni d\'un œuf au plat',
      description: 'Tranche de pain grillé et œuf au plat.',
      priceCfa: 1800,
      imageAsset: 'assets/fast_food_catalog/breakfast_pain_oeuf_au_plat.jpg',
    ),

    // 14. MENUS / COMBOS (4)
    FastDish(
      id: 'menus_formule_burger_frites',
      categoryId: 'menus',
      name: 'Formule burger et frites',
      description: 'Burger, frites dorées et sauce ketchup.',
      priceCfa: 4500,
      imageAsset: 'assets/fast_food_catalog/menus_formule_burger_frites.jpg',
      badge: 'Économique',
    ),
    FastDish(
      id: 'menus_poulet_frit_frites_salade',
      categoryId: 'menus',
      name: 'Poulet frit avec frites et salade',
      description: 'Poulet croustillant, frites, salade et sauce.',
      priceCfa: 6500,
      imageAsset:
          'assets/fast_food_catalog/menus_poulet_frit_frites_salade.jpg',
    ),
    FastDish(
      id: 'menus_hot_dog_chips',
      categoryId: 'menus',
      name: 'Hot-dog avec chips',
      description: 'Hot-dog garni, chips croustillantes et sauce.',
      priceCfa: 3500,
      imageAsset: 'assets/fast_food_catalog/menus_hot_dog_chips.jpg',
    ),
    FastDish(
      id: 'menus_menu_pizza_avec_accompagnement',
      categoryId: 'menus',
      name: 'Pizza pepperoni et frites',
      description: 'Pizza pepperoni avec portion de frites.',
      priceCfa: 7500,
      imageAsset:
          'assets/fast_food_catalog/menus_menu_pizza_avec_accompagnement.jpg',
    ),

    // 15. PACK KFC / POULET FRIT (4)
    FastDish(
      id: 'fried_chicken_ailes_poulet_croustillantes',
      categoryId: 'fried_chicken',
      name: 'Ailes de poulet croustillantes',
      description: 'Ailes dorées et croustillantes, sauce au choix.',
      priceCfa: 4500,
      imageAsset: 'assets/fast_food_catalog/fried_chicken_ailes_poulet_croustillantes.jpg',
      badge: 'Best-seller',
    ),
    FastDish(
      id: 'fried_chicken_tenders_poulet',
      categoryId: 'fried_chicken',
      name: 'Tenders de poulet',
      description: 'Aiguillettes panées avec 2 sauces.',
      priceCfa: 3800,
      imageAsset: 'assets/fast_food_catalog/fried_chicken_tenders_poulet.jpg',
    ),
    FastDish(
      id: 'fried_chicken_pilons_croustillants',
      categoryId: 'fried_chicken',
      name: 'Pilons de poulet croustillants',
      description: 'Pilons marinés et frits, enrobage croustillant.',
      priceCfa: 4000,
      imageAsset:
          'assets/fast_food_catalog/fried_chicken_pilons_croustillants.jpg',
    ),
    FastDish(
      id: 'fried_chicken_poulet_frit_oignons_frits',
      categoryId: 'fried_chicken',
      name: 'Poulet frit et oignons frits',
      description: 'Pièces de poulet frit, onion rings et sauces.',
      priceCfa: 5000,
      imageAsset: 'assets/fast_food_catalog/fried_chicken_poulet_frit_oignons_frits.jpg',
      badge: 'Partage',
    ),

    // 16. GLACES (4)
    FastDish(
      id: 'ice_cream_cornet_vanille',
      categoryId: 'ice_cream',
      name: 'Cornet vanille',
      description: 'Cornet croustillant, glace vanille.',
      priceCfa: 1000,
      imageAsset: 'assets/fast_food_catalog/ice_cream_cornet_vanille.jpg',
    ),
    FastDish(
      id: 'ice_cream_glace_chocolat_coupe',
      categoryId: 'ice_cream',
      name: 'Glace chocolat en coupe',
      description: 'Glace chocolat riche servie en coupe.',
      priceCfa: 1500,
      imageAsset: 'assets/fast_food_catalog/ice_cream_glace_chocolat_coupe.jpg',
    ),
    FastDish(
      id: 'ice_cream_sundae_fraise_ou_fruits',
      categoryId: 'ice_cream',
      name: 'Sundae fraise ou fruits',
      description: 'Glace onctueuse, coulis et fruits.',
      priceCfa: 1600,
      imageAsset:
          'assets/fast_food_catalog/ice_cream_sundae_fraise_ou_fruits.jpg',
    ),
    FastDish(
      id: 'ice_cream_coupe_multiboules',
      categoryId: 'ice_cream',
      name: 'Coupe de glace multiboules',
      description: 'Trois boules au choix.',
      priceCfa: 2000,
      imageAsset: 'assets/fast_food_catalog/ice_cream_coupe_multiboules.jpg',
    ),

    // 17. JUS DE FRUITS (4)
    FastDish(
      id: 'fruit_juices_jus_orange_frais',
      categoryId: 'fruit_juices',
      name: 'Jus d\'orange frais',
      description: 'Orange pressée minute.',
      priceCfa: 1500,
      imageAsset: 'assets/fast_food_catalog/fruit_juices_jus_orange_frais.jpg',
      badge: '100% Naturel',
    ),
    FastDish(
      id: 'fruit_juices_jus_pasteque',
      categoryId: 'fruit_juices',
      name: 'Jus de pastèque',
      description: 'Pastèque fraîche pressée.',
      priceCfa: 1200,
      imageAsset: 'assets/fast_food_catalog/fruit_juices_jus_pasteque.jpg',
    ),
    FastDish(
      id: 'fruit_juices_jus_mangue',
      categoryId: 'fruit_juices',
      name: 'Jus de mangue',
      description: 'Mangue mûre et onctueuse.',
      priceCfa: 1500,
      imageAsset: 'assets/fast_food_catalog/fruit_juices_jus_mangue.jpg',
    ),
    FastDish(
      id: 'fruit_juices_jus_fruits_melanges',
      categoryId: 'fruit_juices',
      name: 'Jus de fruits frais avec glaçons',
      description: 'Mélange de fruits frais et glaçons.',
      priceCfa: 1400,
      imageAsset:
          'assets/fast_food_catalog/fruit_juices_jus_fruits_melanges.jpg',
    ),

    // 18. MILK-SHAKES (4)
    FastDish(
      id: 'milkshakes_milkshake_chocolat',
      categoryId: 'milkshakes',
      name: 'Milk-shake au chocolat',
      description: 'Glace chocolat, lait frais et chantilly.',
      priceCfa: 2000,
      imageAsset: 'assets/fast_food_catalog/milkshakes_milkshake_chocolat.jpg',
      badge: 'Onctueux',
    ),
    FastDish(
      id: 'milkshakes_milk_shake_vanille',
      categoryId: 'milkshakes',
      name: 'Milk-shake vanille',
      description: 'Vanille de Madagascar et lait entier.',
      priceCfa: 1800,
      imageAsset: 'assets/fast_food_catalog/milkshakes_milk_shake_vanille.jpg',
    ),
    FastDish(
      id: 'milkshakes_milk_shake_banane',
      categoryId: 'milkshakes',
      name: 'Milk-shake banane',
      description: 'Banane fraîche mixée et glace vanille.',
      priceCfa: 1800,
      imageAsset: 'assets/fast_food_catalog/milkshakes_milk_shake_banane.jpg',
    ),
    FastDish(
      id: 'milkshakes_milk_shake_fruits_rouges',
      categoryId: 'milkshakes',
      name: 'Milk-shake fruits rouges',
      description: 'Fraise, framboise et lait onctueux.',
      priceCfa: 2000,
      imageAsset:
          'assets/fast_food_catalog/milkshakes_milk_shake_fruits_rouges.jpg',
    ),
  ];
}
