// First example of parameteric model
//   
//    syntax: 
//        //Description
//        variable=value; //Parameter
//        
//        This type of comment tells the name of group to which parameters below
//        this comment will belong 
//    
//       /*[ group name ]*/ 
//


//Below comment tells the group to which a variable will belong
/*[ properties of Sign]*/

//The resolution of the curves. Higher values give smoother curves but may increase the model render time.
resolution = 100; //[10, 20, 30, 50, 100]

//The horizontal radius of the outer ellipse of the sign.
radius = 90;  //[60 : 200]

//Total height of the sign
height = 3;   //[1 : 10]

//Message to be write 
Message = "Emi";
Message2 = "may the force be with you";

$fn = resolution;

difference () {   
    scale([1, 0.4]) difference() {
        cylinder(r = radius, h = 2 * height, center = true);
        translate([0, 0, height])
            cylinder(r = radius - 10, h = height + 1, center = true);
    }

    translate([radius - 5, 0, -1 - height])
        cylinder(h = height * 4, r = 2);

    translate([5 - radius, 0, -1 - height])
         cylinder(h = height * 3, r = 2);

}

linear_extrude(height = height) {
    translate([0, -6]) text(Message, halign = "center", size=24, font="Star Jedi");
    translate([0, -20]) text(Message2, halign = "center", size=5, font="Star Jedi");
}

// Written by Amarjeet Singh Kapoor <amarjeet.kapoor1@gmail.com>
//
// To the extent possible under law, the author(s) have dedicated all
// copyright and related and neighboring rights to this software to the
// public domain worldwide. This software is distributed without any
// warranty.
//
// You should have received a copy of the CC0 Public Domain
// Dedication along with this software.
// If not, see <http://creativecommons.org/publicdomain/zero/1.0/>.
