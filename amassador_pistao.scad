// =====================================================================
//  AMASSADOR DE LATINHA "PISTÃO"  —  biela-manivela com motor de limpador
//  Unidades: mm.   OpenSCAD 2021+
//
//  Como usar:
//   - PECA = "montagem" mostra o conjunto (use ANIMAR=true e View > Animate,
//     FPS 10, Steps 60, para ver o ciclo completo).
//   - Para exportar cada peça: escolha PECA, F6 (Render) e File > Export STL.
//     Todas as peças já estão na orientação de impressão.
// =====================================================================

PECA   = "montagem"; // [montagem, base, cilindro, porta, pistao, biela, virabrequim_motor, virabrequim_mancal, cabecote]
ANIMAR = false;
ANGULO = 180;        // 180 = pistão recolhido (posição de "park"), 0 = fim do curso
CORTE  = false;       // true = vista em corte (metade da frente removida)
ANG    = ANIMAR ? 180 + $t*360 : ANGULO;

$fn = 96;

// ------------------------- LATA -------------------------------------
lata_d = 66;     // lata 350 ml
lata_h = 122;

// ------------------------- MECANISMO --------------------------------
r_man      = 55;    // raio da manivela  -> curso = 110 mm
L_biela    = 190;   // entre-centros da biela
face_fim   = 24;    // altura da coroa do pistão no fim do curso (lata amassada)
pist_d     = 80;    // diâmetro do pistão
pist_h     = 70;
pino_z     = 35;    // altura do pino do pistão acima da coroa
coroa_t    = 18;    // espessura da coroa (face que amassa)
folga_cil  = 0.8;
furo_cil   = pist_d + folga_cil;

pino_fim   = face_fim + pino_z;
z_vira     = pino_fim + L_biela + r_man;   // altura do eixo do virabrequim (304)

// ------------------------- ESTRUTURA --------------------------------
base_t   = 18;
cil_od   = 100;
cil_h    = 210;
tampa_t  = 15;
z_tampa  = cil_h + tampa_t;      // topo da tampa (225)
haste    = 65;                    // barras roscadas M8 em (±65, ±65)
m8       = 8.6;
porca8   = 15.3;                  // porca M8 (13 mm entre faces) + folga

janela_w = 76;                    // largura da janela de carga
janela_h = 136;                   // altura reta da janela (arco acima)
mold_h   = 182;                   // altura da moldura frontal

// dobradiça da porta (pino de 3 mm vertical)
dob_x = -54.5;
dob_y = -56.5;

// rolamentos 608 (8 x 22 x 7)
rol_d = 22.15;
rol_w = 7;

// espessuras axiais (eixo Y) no virabrequim
biela_t = 2*rol_w;                // 14: dois 608 lado a lado
arruela = 1.6;                    // arruela M8
web_t   = 10;
web_in  = biela_t/2 + arruela;    // 8.6
web_out = web_in + web_t;         // 18.6
torreB_in  = web_out + arruela;   // 20.2  (torre do mancal, lado frente -Y)
torreB_t   = 12;
torreA_in  = 32;                  // torre do motor (lado trás +Y) - ajuste ao seu motor
torreA_t   = 12;
motor_furo = 30;                  // furo para o ressalto do eixo do motor
motor_furos_r = 38;               // círculo de furação de fixação do motor (MEÇA O SEU)
motor_furos_d = 6.6;

// =====================================================================
//  UTILITÁRIOS
// =====================================================================
module teardrop2d(d) {            // furo horizontal imprimível sem suporte
    hull() { circle(d=d); translate([0, d/2*sqrt(2)]) square(0.01, center=true); }
}
module furo_y(d, l) {             // furo ao longo de Y, ponta para +Z
    rotate([90,0,0]) linear_extrude(l, center=true) teardrop2d(d);
}
module barras_xy() {
    for (sx=[-1,1], sy=[-1,1]) translate([sx*haste, sy*haste, 0]) children();
}
module nervura(x, y0, y1, z0, h) { // nervura triangular no plano YZ
    translate([x-3,0,0]) rotate([90,0,90]) linear_extrude(6)
        polygon([[y0,z0],[y1,z0],[y0,z0+h]]);
}

// =====================================================================
//  BASE (bigorna)  — imprimir como está
// =====================================================================
module base() {
    difference() {
        union() {
            translate([-80,-80,-base_t]) cube([160,160,base_t]);
            // anel em "C" que centraliza o cilindro (aberto na frente)
            difference() {
                cylinder(d=furo_cil-0.6, h=3);
                translate([0,0,-1]) cylinder(d=furo_cil-10, h=5);
                translate([-janela_w/2-1, -60, -1]) cube([janela_w+2, 60, 5]);
            }
        }
        // ninho da lata (coloque 3 mm de borracha/EVA aqui)
        translate([0,0,-3]) cylinder(d=lata_d+3, h=4);
        // barras + porcas embutidas por baixo
        barras_xy() {
            translate([0,0,-base_t-1]) cylinder(d=m8, h=base_t+2);
            translate([0,0,-base_t-1]) cylinder(d=porca8, h=8, $fn=6);
        }
        // canal para os fios do microswitch (lado direito)
        translate([50,-56,-2]) cube([31,8,3]);
    }
}

// =====================================================================
//  CILINDRO (bloco com aletas, janela e moldura da porta) — imprimir em pé
// =====================================================================
module janela() {
    translate([-janela_w/2, -80, -1]) cube([janela_w, 80, janela_h+1]);
    // topo em arco ogival (45°) para imprimir sem suporte
    translate([0,-40,janela_h]) rotate([0,45,0])
        cube([janela_w/sqrt(2), 80, janela_w/sqrt(2)], center=true);
}

module cilindro() {
    difference() {
        union() {
            cylinder(d=cil_od, h=cil_h);
            // espiga de encaixe na tampa
            translate([0,0,cil_h]) cylinder(d=94, h=3);
            // aletas de arrefecimento (chanfradas a 45°, sem suporte)
            for (z=[8:16:cil_h-14]) translate([0,0,z]) {
                cylinder(d1=cil_od, d2=122, h=11);
                translate([0,0,11]) cylinder(d=122, h=2);
            }
            // moldura frontal plana
            translate([-50,-56,0]) cube([100,36,mold_h]);
            // dobradiça fixa (2 juntas)
            for (zz=[[2,20],[158,176]]) {
                translate([dob_x,dob_y,zz[0]]) cylinder(d=8, h=zz[1]-zz[0], $fn=40);
                translate([dob_x-0.5,-60,zz[0]]) cube([5.1,10,zz[1]-zz[0]]);
            }
        }
        // furo do cilindro + alargamento cônico no topo (folga da biela)
        translate([0,0,-1]) cylinder(d=furo_cil, h=cil_h+10);
        translate([0,0,190]) cylinder(d1=furo_cil, d2=90, h=cil_h-190+3.01);
        janela();
        // pino da dobradiça
        translate([dob_x,dob_y,-1]) cylinder(d=3.4, h=200, $fn=24);
        // microswitch KW11 (20 x 10 x 6.4) com a haste para fora da moldura
        translate([41,-56.1,60]) cube([6.6,11,20.5]);
        for (z=[65.25,74.75]) translate([40,-51,z]) rotate([0,90,0]) cylinder(d=2.2, h=12, $fn=16);
        translate([46,-50,62]) cube([5,3,16]);         // saída dos fios
        // ímã do fecho (8 x 3)
        translate([44,-56.01,150]) rotate([-90,0,0]) cylinder(d=8.3, h=3.3, $fn=32);
    }
}

// =====================================================================
//  PORTA com visor de acrílico (dá para ver o pistão trabalhando)
//  Imprimir deitada (face externa para baixo, já orientada).
// =====================================================================
module porta_no_lugar() {
    difference() {
        union() {
            translate([-46,-60.5,1]) cube([92,4,177]);
            for (zz=[[22,40],[134,152]]) {
                translate([dob_x,dob_y,zz[0]]) cylinder(d=8, h=zz[1]-zz[0], $fn=40);
                translate([dob_x,-60.5,zz[0]]) cube([-45-dob_x,4,zz[1]-zz[0]]);
            }
        }
        translate([dob_x,dob_y,-1]) cylinder(d=3.4, h=200, $fn=24);
        // visor: abertura + rebaixo de 2 mm por dentro para acrílico 2 mm (72 x 148)
        translate([-32,-62,20]) cube([64,8,140]);
        translate([-36.2,-58.5,15.8]) cube([72.4,2.1,148.4]);
        translate([44,-56.4,150]) rotate([90,0,0]) cylinder(d=8.3, h=3.3, $fn=32);
        translate([39,-62,88]) cube([8,8,26]);   // rebaixo para o dedo abrir
    }
}
module porta() { // orientação de impressão
    rotate([90,0,0]) translate([0,60.5,0]) porta_no_lugar();
}

// =====================================================================
//  PISTÃO — estilo automotivo: cinta de anéis, saia "slipper" (só nos lados
//  de empuxo), cubos do pino aparentes. Coroa para baixo (é ela que amassa).
//  Imprimir como está (coroa na mesa).
// =====================================================================
anel_h    = 22;   // altura da cinta dos anéis (redonda)
saia_flat = 30;   // recuo plano nos lados do pino
cubo_face = 37;   // face externa dos cubos do pino

module pistao() {
    difference() {
        union() {
            cylinder(d=pist_d, h=anel_h);
            intersection() {                       // saia "slipper" só em ±X
                cylinder(d=pist_d, h=pist_h);
                translate([-50,-saia_flat,0]) cube([100, 2*saia_flat, pist_h]);
            }
            for (s=[-1,1]) {                       // cubos do pino redondos
                translate([0, s*(8+cubo_face)/2, pino_z]) rotate([90,0,0])
                    cylinder(r=12, h=cubo_face-8, center=true);
                hull() {                           // nervura até a coroa
                    translate([0, s*(8+cubo_face)/2, pino_z]) rotate([90,0,0])
                        cylinder(r=7, h=cubo_face-8, center=true);
                    translate([-7, s>0 ? 8 : -cubo_face, anel_h-1]) cube([14, cubo_face-8, 1]);
                }
            }
        }
        // cavidade interna
        intersection() {
            translate([0,0,coroa_t]) cylinder(d=pist_d-12, h=pist_h);
            translate([-50,-27,coroa_t]) cube([100,54,pist_h]);
        }
        // saia aberta nos lados do pino, acima do cubo (como no pistão real)
        for (s=[-1,1]) difference() {
            translate([-24, s>0 ? 24 : -60, pino_z]) cube([48,36,pist_h]);
            translate([0, s*(8+cubo_face)/2, pino_z]) rotate([90,0,0])
                cylinder(r=12, h=cubo_face-8+0.02, center=true);
        }
        translate([-13,-8,coroa_t]) cube([26,16,pist_h]);   // vão da biela
        // canaletas dos anéis
        for (z=[5,10.5,16]) translate([0,0,z]) difference() {
            cylinder(d=pist_d+1, h=2.2);
            translate([0,0,-1]) cylinder(d=pist_d-3, h=5);
        }
        // pino: M8x70, cabeça e porca embutidas nos cubos
        translate([0,0,pino_z]) furo_y(8.3, 2*cubo_face+2);
        for (s=[-1,1]) translate([0, s*cubo_face, pino_z]) furo_y(16.5, 11);
        // "dente": parafuso M6 rosqueado fora de centro na coroa
        translate([25,0,-1]) cylinder(d=5.0, h=16, $fn=24);
    }
}

// =====================================================================
//  BIELA — haste em "I", olhal grande bipartido (capa + 2 parafusos M4).
//  Corpo e capa impressos deitados (furos dos rolamentos em Z).
// =====================================================================
module olhal_grande() {
    union() {
        cylinder(d=34, h=biela_t);
        for (s=[-1,1]) hull() {          // ressaltos redondos dos parafusos
            translate([-12, s*17, biela_t/2]) rotate([0,90,0]) cylinder(r=biela_t/2, h=24, $fn=40);
            translate([-12, s*12, 0]) cube([24,1,biela_t]);
        }
    }
}
module furos_olhal() {
    translate([0,0,-1]) cylinder(d=rol_d, h=biela_t+2);
    for (s=[-1,1]) translate([-14, s*17, biela_t/2]) rotate([0,90,0]) cylinder(d=4.4, h=28, $fn=20);
}
module biela_corpo() {
    difference() {
        union() {
            intersection() { olhal_grande(); translate([0,-30,0]) cube([30,60,biela_t]); }
            hull() {                                   // haste afunilada
                translate([12,-13,0]) cube([1,26,biela_t]);
                translate([L_biela-12,-9,0]) cube([1,18,biela_t]);
            }
            translate([L_biela,0,0]) cylinder(d=24, h=biela_t);
        }
        furos_olhal();
        translate([L_biela,0,-1]) cylinder(d=8.4, h=biela_t+2, $fn=40);
        // perfil em I: rebaixo raso nas duas faces
        for (z=[-0.01, biela_t-2]) translate([0,0,z]) linear_extrude(2.01)
            polygon([[30,-9.2],[L_biela-26,-5.6],[L_biela-22,0],[L_biela-26,5.6],[30,9.2],[24,0]]);
    }
}
module biela_capa() {
    difference() {
        intersection() { olhal_grande(); translate([-30,-30,0]) cube([30,60,biela_t]); }
        furos_olhal();
    }
}
module biela() {                                               // montada
    biela_corpo(); biela_capa();
    color("dimgray") for (s=[-1,1]) {
        translate([12, s*17, biela_t/2]) rotate([0,90,0]) cylinder(d=7, h=2.8, $fn=6);   // cabeças M4
        translate([-15.2, s*17, biela_t/2]) rotate([0,90,0]) cylinder(d=7.6, h=3.2, $fn=6); // porcas
    }
}
module biela_impressao() { biela_corpo(); translate([-6,0,0]) biela_capa(); }

// =====================================================================
//  VIRABREQUIM — duas "bochechas" com contrapeso. Moente = parafuso M8.
// =====================================================================
module bochecha() {
    union() {
        hull() { cylinder(r=26, h=web_t); translate([r_man,0,0]) cylinder(r=14, h=web_t); }
        intersection() {                         // contrapeso
            cylinder(r=58, h=web_t);
            translate([-60,-60,0]) cube([60,120,web_t]);
        }
    }
}
module virabrequim_motor() {   // lado do motor (+Y). Face z=0 = lado do motor
    difference() {
        bochecha();
        translate([r_man,0,-1]) cylinder(d=8.4, h=web_t+2, $fn=40);
        translate([r_man,0,-1]) cylinder(d=porca8, h=7.5, $fn=6);     // porca do moente
        translate([0,0,-1]) cylinder(d=14, h=web_t+2);                // porca do eixo do motor
        // 2 furos M5 para parafusar no braço de aço original do motor
        for (x=[-18,-32]) translate([x,0,-1]) cylinder(d=5.4, h=web_t+2, $fn=24);
        for (x=[-18,-32]) translate([x,0,web_t-4]) cylinder(d=9.6, h=5, $fn=6);
    }
}
module virabrequim_mancal() {  // lado do mancal (-Y). Face z=0 = lado de dentro
    difference() {
        bochecha();
        translate([r_man,0,-1]) cylinder(d=8.4, h=web_t+2, $fn=40);
        translate([r_man,0,web_t-5.5]) cylinder(d=porca8, h=6, $fn=6); // cabeça do moente
        translate([0,0,-1]) cylinder(d=8.4, h=web_t+2, $fn=40);
        translate([0,0,-1]) cylinder(d=porca8, h=6.5, $fn=6);           // cabeça do munhão
    }
}

// =====================================================================
//  CABEÇOTE — tampa + torre do mancal + torre do motor. Imprimir como está.
// =====================================================================
module cabecote() {
    zt = z_vira + 45;
    difference() {
        union() {
            translate([-80,-80,cil_h]) cube([160,160,tampa_t]);
            // torre do mancal (-Y)
            translate([-45,-torreB_in-torreB_t,z_tampa-0.01]) cube([90,torreB_t,zt-z_tampa]);
            // torre do motor (+Y)
            translate([-45,torreA_in,z_tampa-0.01]) cube([90,torreA_t,zt-z_tampa]);
            for (x=[-42,42]) {
                nervura(x, -torreB_in-torreB_t+0.5, -58, z_tampa, 70);
                nervura(x, torreA_in+torreA_t-0.5, 70, z_tampa, 70);
            }
        }
        // encaixe da espiga do cilindro
        translate([0,0,cil_h-0.01]) cylinder(d=94.6, h=3.4);
        // rasgo de passagem da biela
        translate([-48,-9,cil_h-1]) cube([96,18,tampa_t+2]);
        // barras roscadas
        barras_xy() translate([0,0,cil_h-1]) cylinder(d=m8, h=tampa_t+2);
        // mancal: 608 assentado pelo lado de dentro, alívio de 13 mm atrás
        translate([0,-torreB_in-rol_w/2+0.01,z_vira]) furo_y(rol_d, rol_w);
        translate([0,-torreB_in-torreB_t/2,z_vira]) furo_y(13, torreB_t+2);
        // motor: furo do ressalto do eixo + furação de fixação
        translate([0,torreA_in+torreA_t/2,z_vira]) furo_y(motor_furo, torreA_t+2);
        for (a=[90,210,330])
            translate([motor_furos_r*cos(a),torreA_in+torreA_t/2,z_vira+motor_furos_r*sin(a)])
                furo_y(motor_furos_d, torreA_t+2);
    }
}

// =====================================================================
//  MONTAGEM
// =====================================================================
function pino_z_at(t) = z_vira - (r_man*cos(t) + sqrt(L_biela*L_biela - pow(r_man*sin(t),2)));

function cp_at(t)    = [r_man*sin(t), 0, z_vira - r_man*cos(t)];
function crown_at(t) = pino_z_at(t) - pino_z;

module pos_pistao(t)  { translate([0,0,crown_at(t)]) pistao(); }
module pos_biela(t) {
    cp = cp_at(t); zp = pino_z_at(t);
    beta = atan2(-(zp - cp[2])/L_biela, (0 - cp[0])/L_biela);
    translate(cp) rotate([0,beta,0]) translate([0,biela_t/2,0]) rotate([90,0,0]) biela();
}
module pos_vira(t) {
    bw = atan2(cos(t), sin(t));
    translate([0, web_out, z_vira]) rotate([0,bw,0]) rotate([90,0,0]) virabrequim_motor();
    translate([0,-web_in, z_vira]) rotate([0,bw,0]) rotate([90,0,0]) virabrequim_mancal();
}

module montagem() {
    t = ANG;
    crown = crown_at(t);
    color("dimgray")      base();
    color("silver", 0.55) cilindro();
    color("orange", 0.7)  porta_no_lugar();
    color("gainsboro")    pos_pistao(t);
    color("goldenrod")    pos_biela(t);
    color("firebrick")    pos_vira(t);
    color("slategray")    cabecote();
    color("lightsteelblue") barras_xy() translate([0,0,-base_t]) cylinder(d=8, h=z_tampa+base_t+10, $fn=20);
    hl = min(lata_h, max(crown - 3, 14));
    color("red", 0.9) cylinder(d=lata_d, h=hl);
    color("black") translate([0, torreA_in+torreA_t, z_vira]) {   // motor (representação)
        translate([-35,0,-30]) cube([70,40,60]);
        translate([-35,20,0]) rotate([0,-90,0]) cylinder(d=60, h=110);
    }
}

// verificação de interferência (uso interno): CHECK = "biela-cilindro" etc.
CHECK = "";
module check(t) {
    if (CHECK=="biela-cilindro")  intersection() { pos_biela(t); cilindro(); }
    if (CHECK=="biela-cabecote")  intersection() { pos_biela(t); cabecote(); }
    if (CHECK=="vira-cabecote")   intersection() { pos_vira(t);  cabecote(); }
    if (CHECK=="pistao-cilindro") intersection() { pos_pistao(t); cilindro(); }
    if (CHECK=="biela-pistao")    intersection() { pos_biela(t); pos_pistao(t); }
    if (CHECK=="biela-vira")      intersection() { pos_biela(t); pos_vira(t); }
}

// =====================================================================
if (CHECK!="")                         check(ANG);
else if (PECA=="montagem") {
    if (CORTE) difference() { montagem(); translate([-200,-400,-50]) cube([400,400,500]); }
    else montagem();
}
else if (PECA=="base")                base();
else if (PECA=="cilindro")            cilindro();
else if (PECA=="porta")               porta();
else if (PECA=="pistao")              pistao();
else if (PECA=="biela")               biela_impressao();
else if (PECA=="virabrequim_motor")   virabrequim_motor();
else if (PECA=="virabrequim_mancal")  virabrequim_mancal();
else if (PECA=="cabecote")            translate([0,0,-cil_h]) cabecote();
