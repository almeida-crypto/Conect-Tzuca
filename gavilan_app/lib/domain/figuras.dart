/// Figuras de los productos: el dibujo que se ve cuando no hay foto.
///
/// En la base solo se guarda el id (products.icon), así que un id que ya existe no se cambia ni se quita.
/// Los dibujos están en assets/figuras/ y salen de tool/figuras.py.
library;

enum GrupoFigura {
  bebidas('Bebidas'),
  comida('Comida preparada'),
  despensa('Abarrotes'),
  casa('Casa y cuidado personal'),
  ropa('Ropa y arreglo'),
  otros('Otros');

  const GrupoFigura(this.label);
  final String label;
}

class Figura {
  const Figura(this.nombre, this.grupo, this.palabras);

  /// Lo que se lee debajo del dibujo.
  final String nombre;
  final GrupoFigura grupo;

  /// Nombres de productos que le tocan, sin acentos y en minúsculas (separados por coma).
  final String palabras;
}

const figuras = <String, Figura>{
  'refresco': Figura(
    'Refresco',
    GrupoFigura.bebidas,
    'refresco,coca,coca-cola,cocacola,pepsi,sprite,fanta,sidral,manzanita,squirt,soda,mirinda,cristal,energetica,'
        'bebida energetica,bebida,boing,te helado',
  ),
  'agua': Figura(
    'Agua y hielo',
    GrupoFigura.bebidas,
    'agua,garrafon,hielo,agua mineral,suero,suero rehidratante,electrolit',
  ),
  'jugo': Figura(
    'Jugos y aguas frescas',
    GrupoFigura.bebidas,
    'jugo,agua fresca,agua de,horchata,jamaica,licuado,malteada,frappe,naranjada,limonada,smoothie,chamoyada,raspado',
  ),
  'cerveza': Figura(
    'Cerveza y licor',
    GrupoFigura.bebidas,
    'cerveza,caguama,michelada,licor,tequila,ron,vino,whisky,mezcal,vodka,xtabentun,six',
  ),
  'cafe': Figura('Café y chocolate', GrupoFigura.bebidas, 'cafe,te,capuchino,chocolate caliente,atole,nescafe,champurrado'),
  'taco': Figura(
    'Tacos y antojitos',
    GrupoFigura.comida,
    'taco,panucho,salbut,salbute,empanada,quesadilla,tostada preparada,sope,gordita,tamal,vaporcito,codzito,burrito,'
        'nacho,antojito,papadzul,polcan,flauta,enchilada,elote,esquite',
  ),
  'platillo': Figura(
    'Platillo o comida corrida',
    GrupoFigura.comida,
    'comida,comida corrida,platillo,guisado,sopa de lima,caldo,mole,relleno negro,frijol con puerco,desayuno,'
        'chilaquiles,puchero,queso relleno,mondongo,chocolomo,escabeche,ensalada,spaghetti,charola',
  ),
  'torta': Figura(
    'Tortas y hamburguesas',
    GrupoFigura.comida,
    'torta,hamburguesa,sandwich,sandwichon,hot dog,hotdog,perro caliente,lonche',
  ),
  'pizza': Figura('Pizza', GrupoFigura.comida, 'pizza,rebanada de pizza'),
  'carne': Figura(
    'Carne y embutidos',
    GrupoFigura.comida,
    'carne,res,bistec,puerco,cerdo,cochinita,lechon,poc chuc,longaniza,chorizo,jamon,salchicha,tocino,chicharra,'
        'chicharron,costilla,arrachera,molida,mortadela',
  ),
  'pollo': Figura('Pollo', GrupoFigura.comida, 'pollo,alitas,pechuga,nuggets,boneless,pavo,pierna'),
  'pescado': Figura(
    'Pescado y mariscos',
    GrupoFigura.comida,
    'pescado,camaron,mojarra,ceviche,coctel,pulpo,filete,marisco,mero,tikin xic',
  ),
  'postre': Figura(
    'Postres y pastel',
    GrupoFigura.comida,
    'postre,pastel,flan,gelatina,pay,cheesecake,arroz con leche,marquesita,crepa,cupcake,panque,pastelito,gansito,'
        'dona,churro,brownie,pan dulce relleno',
  ),
  'botana': Figura(
    'Papitas y botanas',
    GrupoFigura.despensa,
    'papas,papitas,sabritas,botana,chicharrones,chicharrones de harina,chicharrin,cacahuate,doritos,cheetos,takis,'
        'churritos,ruffles,palomitas,semillas,pepitas,totopos,frituras',
  ),
  'dulce': Figura(
    'Dulces y chocolates',
    GrupoFigura.despensa,
    'dulce,chocolate,paleta,paleta de dulce,chicle,caramelo,mazapan,bubulubu,tamarindo,gomitas,pulparindo,malvavisco,'
        'cocada,palanqueta',
  ),
  'galleta': Figura('Galletas y cereal', GrupoFigura.despensa, 'galleta,emperador,marias,oreo,cereal,granola,barrita'),
  'pan': Figura(
    'Pan',
    GrupoFigura.despensa,
    'pan,concha,bolillo,frances,pan frances,barra de pan,bimbo,hojaldra,cuerno,telera,pan dulce,pan de caja',
  ),
  'tortilla': Figura('Tortillas y masa', GrupoFigura.despensa, 'tortilla,tostada,masa,maseca,harina de maiz,minsa'),
  'huevo': Figura('Huevo', GrupoFigura.despensa, 'huevo,blanquillo,reja de huevo'),
  'leche': Figura(
    'Leche, queso y crema',
    GrupoFigura.despensa,
    'leche,queso,crema,yogurt,yoghurt,yakult,mantequilla,margarina,lala,quesillo,media crema,lechera',
  ),
  'grano': Figura(
    'Arroz, frijol y harina',
    GrupoFigura.despensa,
    'arroz,frijol,azucar,sal,harina,lenteja,sopa,pasta,sopa de pasta,maiz,avena,maruchan,espagueti,garbanzo,ibes',
  ),
  'lata': Figura('Latas y conservas', GrupoFigura.despensa, 'lata,atun,sardina,chiles,frijoles refritos,elotitos,enlatado'),
  'aceite': Figura(
    'Aceite, salsas y condimentos',
    GrupoFigura.despensa,
    'aceite,salsa,mayonesa,catsup,mostaza,vinagre,recado,consome,condimento,achiote,manteca,knorr,miel,mermelada,'
        'pimienta,especia',
  ),
  'fruta': Figura(
    'Fruta',
    GrupoFigura.despensa,
    'fruta,manzana,platano,naranja,limon,sandia,melon,papaya,mango,pina,uva,fresa,pera,guayaba,mandarina,coco,pitahaya,'
        'saramuyo,aguacate',
  ),
  'verdura': Figura(
    'Verdura',
    GrupoFigura.despensa,
    'verdura,tomate,jitomate,cebolla,chile,chile habanero,papa,papas por kilo,zanahoria,lechuga,cilantro,pepino,'
        'calabaza,chayote,rabano,col,repollo,chaya,ajo,brocoli,espinaca',
  ),
  'helado': Figura('Helados y paletas', GrupoFigura.despensa, 'helado,nieve,paleta de hielo,paleta helada,bolis,sorbete'),
  'limpieza': Figura(
    'Limpieza',
    GrupoFigura.casa,
    'limpieza,jabon,detergente,cloro,suavizante,fabuloso,pinol,escoba,trapeador,jerga,fibra,ariel,roma,salvo,axion,'
        'bolsa de basura,insecticida,aromatizante,veladora,cubeta',
  ),
  'papel': Figura(
    'Papel y desechables',
    GrupoFigura.casa,
    'papel higienico,papel de bano,servilleta,servitoalla,papel aluminio,panuelos,kleenex,desechable,vaso desechable,'
        'plato desechable,vasos,platos,popote,envase,para llevar',
  ),
  'higiene': Figura(
    'Aseo personal',
    GrupoFigura.casa,
    'shampoo,champu,acondicionador,pasta de dientes,cepillo de dientes,desodorante,jabon de tocador,jabon liquido,'
        'toallas femeninas,toalla femenina,rastrillo,crema corporal,gel,talco,bloqueador,bloqueador solar,repelente,'
        'papel facial,enjuague bucal,preservativo,condon',
  ),
  'bebe': Figura('Pañales y bebé', GrupoFigura.casa, 'panal,biberon,toallitas,toallitas humedas,formula,chupon,gerber,bebe'),
  'farmacia': Figura(
    'Medicinas',
    GrupoFigura.casa,
    'medicina,paracetamol,ibuprofeno,aspirina,naproxeno,jarabe,antigripal,omeprazol,antiacido,loratadina,alcohol,'
        'agua oxigenada,algodon,gasa,curita,venda,termometro,cubrebocas,vitamina,suero oral,prueba de embarazo,pastilla,'
        'alka-seltzer,pomada',
  ),
  'mascota': Figura(
    'Mascotas',
    GrupoFigura.casa,
    'croqueta,perro,gato,alimento para perro,alimento para gato,whiskas,pedigree,correa,arena para gato,mascota',
  ),
  'ropa': Figura(
    'Ropa',
    GrupoFigura.ropa,
    'ropa,playera,camisa,blusa,pantalon,vestido,falda,short,sudadera,chamarra,hipil,guayabera,calcetin,boxer,brasier,'
        'pants,licra,uniforme,jeans,mezclilla,traje',
  ),
  'zapato': Figura('Zapatos', GrupoFigura.ropa, 'zapato,tenis,sandalia,huarache,bota,chancla,zapatilla,tacones,flats'),
  'accesorio': Figura(
    'Bolsas y accesorios',
    GrupoFigura.ropa,
    'bolsa,bolso,mochila,cartera,cinturon,gorra,sombrero,lentes,reloj,arete,collar,pulsera,anillo,diadema',
  ),
  'belleza': Figura(
    'Maquillaje y belleza',
    GrupoFigura.ropa,
    'labial,maquillaje,rimel,perfume,esmalte,sombras,base,tinte,colonia,brillo,corrector,locion,unas',
  ),
  'papeleria': Figura(
    'Papelería',
    GrupoFigura.otros,
    'cuaderno,libreta,lapiz,pluma,borrador,sacapuntas,regla,colores,tijeras,pegamento,resistol,hoja,hojas,cartulina,'
        'papel,papel china,papel crepe,foami,folder,sobre,monografia,mapa,copia,impresion,enmicado,engargolado,escaneo,'
        'cinta adhesiva,grapas,clips,plumon,marcatextos,plastilina,lapiz adhesivo,juego de geometria',
  ),
  'herramienta': Figura(
    'Ferretería',
    GrupoFigura.otros,
    'martillo,clavo,tornillo,pija,taquete,alambre,cemento,cal,mortero,varilla,block,tubo,codo,llave,llave de paso,'
        'manguera,pintura,thinner,brocha,rodillo,lija,silicon,desarmador,machete,candado,pinza,cinta teflon,pegamento pvc',
  ),
  'electrico': Figura(
    'Focos, pilas y cables',
    GrupoFigura.otros,
    'foco,pila,pilas,cable,contacto,apagador,extension,cinta de aislar,lampara,bateria,linterna,ventilador',
  ),
  'celular': Figura(
    'Recargas y celular',
    GrupoFigura.otros,
    'recarga,telcel,saldo,celular,funda,mica,cargador,audifonos,chip,cable usb,tiempo aire',
  ),
  'juguete': Figura('Juguetes', GrupoFigura.otros, 'juguete,muneca,carrito,pelota,peluche,globo,rompecabezas,trompo'),
  'regalo': Figura('Regalos y fiesta', GrupoFigura.otros, 'regalo,taza,vela,adorno,llavero,pinata,flores,ramo,recuerdo,mono'),
  'otro': Figura('Otra cosa', GrupoFigura.otros, ''),
};

String _sinAcentos(String s) {
  const con = 'áéíóúüñ';
  const sin = 'aeiouun';
  final b = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = con.indexOf(c);
    b.write(i < 0 ? c : sin[i]);
  }
  return b.toString();
}

/// "bolsa de…", "orden de…": lo que importa es lo que va dentro.
final _envase = RegExp(
  r'^(\d+\s*)?(bolsa|caja|cajita|paquete|kilo|medio kilo|litro|orden|vaso|botella|pieza|docena|media docena|bote|frasco) '
  r'(de|con) ',
);

String? _buscar(String nombre) {
  String? mejor;
  var donde = 1 << 30;
  var largo = 0;
  for (final MapEntry(key: id, value: f) in figuras.entries) {
    if (f.palabras.isEmpty) continue;
    for (final p in f.palabras.split(',')) {
      // Palabra completa, en singular o plural: "sal" no es "salsa".
      final i = RegExp('(?:^|[^a-z0-9])(${RegExp.escape(p)})(?:e?s)?(?![a-z0-9])').firstMatch(nombre)?.start;
      if (i == null) continue;
      // Manda lo que se dice primero ("jugo de naranja" es jugo); si empatan, lo más preciso.
      if (i < donde || (i == donde && p.length > largo)) {
        mejor = id;
        donde = i;
        largo = p.length;
      }
    }
  }
  return mejor;
}

/// La figura que le toca a un producto por su nombre. null si no se reconoce.
String? figuraPara(String nombre) {
  final n = _sinAcentos(nombre.trim());
  if (n.length < 2) return null;
  final dentro = n.replaceFirst(_envase, '');
  // "bolsa de basura" y "bolsa de mano" sí son la bolsa: solo se mira adentro si se reconoce.
  final entero = _buscar(n);
  if (dentro == n) return entero;
  if (entero == 'limpieza') return entero;
  return _buscar(dentro) ?? entero;
}

/// Figuras cuyo nombre o productos coinciden con lo que se busca.
bool figuraCoincide(Figura f, String busqueda) {
  final q = _sinAcentos(busqueda.trim());
  return q.isEmpty || _sinAcentos(f.nombre).contains(q) || f.palabras.split(',').any((p) => p.startsWith(q));
}
