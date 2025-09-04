// Параметри коробочки
box_length = 70;      // Довжина коробочки (X)
box_width = 70;       // Ширина коробочки (Y)
box_height = 40;      // Висота коробочки (Z)
wall_thickness = 2;   // Товщина стінок
corner_radius = 10;    // Радіус заокруглення кутів

// Параметри вирізу для кришки
cutout_depth = 2;     // Глибина вирізу від верху коробки

// Параметри трикутних пазів
groove_height = cutout_depth;    // Висота трикутного пазу
groove_width = wall_thickness/2;     // Ширина пазу внизу (біля основи)

// Параметри кришки
lid_tolerance = 0;  // Зазор для легкого ковзання
lid_height = wall_thickness + cutout_depth; // Висота кришки

// Параметри для друку
$fn = 50;            // Роздільна здатність кривих

// Модуль для створення заокругленого прямокутника (2D профіль)
module rounded_rect_2d(length, width, radius) {
    offset(r = radius)
        square([length - 2*radius, width - 2*radius], center = true);
}

// Коробка з вирізом і пазами
module box_with_grooves() {
    difference() {
        // Базова коробка
        linear_extrude(height = box_height)
            rounded_rect_2d(box_length, box_width, corner_radius);
        
        // Внутрішня порожнина
        translate([0, 0, wall_thickness])
            linear_extrude(height = box_height)
                rounded_rect_2d(
                    box_length - 2*wall_thickness, 
                    box_width - 2*wall_thickness, 
                    max(0.1, corner_radius - wall_thickness)
                );
        
        // Виріз на передній короткій стінці
        translate([-box_length/2 - 1, -(box_width - 2*wall_thickness)/2, box_height - cutout_depth])
            cube([wall_thickness + corner_radius, box_width - 2*wall_thickness, cutout_depth + 1]);
        
        // Лівий трикутний паз (вздовж лівої довгої стінки)
        translate([-box_length/2 - corner_radius, -box_width/2 + wall_thickness, box_height - groove_height])
            rotate([90, 0, 0])
                rotate([0, 90, 0])
                    linear_extrude(height = box_length )
                        polygon(points = [
                            [0.2, 0],
                            [- groove_width, 0],
                            [0, groove_height]
                        ]);
        
        // Правий трикутний паз (вздовж правої довгої стінки)
        translate([-box_length/2 , box_width/2 - wall_thickness, box_height - groove_height])
            rotate([-90, 0, 0])
                rotate([0, 90, 0])
                    linear_extrude(height = box_length - corner_radius)
                        polygon(points = [
                            [0.2, 0],
                            [- groove_width, 0],
                            [0, -groove_height]
                        ]);
    }

}

// Кришка з пазами
module lid_with_grooves() {
    // Розміри кришки
    lid_length = box_length ;
    lid_width = box_width ;
    
    difference() {
        // Плаский паралелепіпед з заокругленими краями
        linear_extrude(height = lid_height)
            rounded_rect_2d(lid_length, lid_width, corner_radius - wall_thickness);
        
        // Лівий трикутний паз на кришці (перевернутий і зміщений)
         // Лівий трикутний паз (вздовж лівої довгої стінки)
        
        translate([-lid_length/2 - corner_radius + wall_thickness, -lid_width/2+lid_tolerance+ groove_width*2, lid_height - cutout_depth])
         
            rotate([90, 0, 0])
                rotate([0, 90, 0])
                    linear_extrude(height = box_length  )
                        polygon(points = [
                            
                            [0, 0],
                            [- groove_width*3, 0],
                            [-groove_width*3, groove_height*3]


                        ]);
        
        // Правий трикутний паз (вздовж правої довгої стінки)
        translate([-lid_length/2 - corner_radius, lid_width/2-lid_tolerance - groove_width - groove_width, lid_height - cutout_depth])
             rotate([-90, 0, 0])
                rotate([0, 90, 0])
                    linear_extrude(height = box_length )
                        polygon(points = [
                             [0, 0],
                            [- groove_width*3, 0],
                            [-groove_width*3, -groove_height*3]
                        ]);
    
    translate([lid_length/2 - corner_radius - 0.1, -box_width/2-0.1, cutout_depth])    
        cube ([corner_radius+0.2, box_width+0.2, cutout_depth + 0.2]);

    }
}

// Генеруємо коробку
color("SteelBlue", 0.8)
    box_with_grooves();

// Кришка з пазами поруч для друку
color("Orange", 0.8)
    translate([0, box_width + 5, 0])
        lid_with_grooves();

// Для демонстрації кришки в зібраному вигляді (розкоментуйте)
// color("Orange", 0.5)
//     translate([0, 0, box_height - lid_height])
//         lid_with_grooves();

echo("Коробка і кришка з пазами готові");
echo(str("Висота кришки: ", lid_height, " мм"));    