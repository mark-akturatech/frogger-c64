#importonce
// Characters

//----------------------------------------------------------------------------------------------------------------------
// Multicolor characters of the turtles, 8 bytes each: the upper of their two screen rows, three characters to a
// picture. Set-up copies each picture into the first character set with an upside-down copy as the lower row;
// data__graphics_block_list holds the address of each.
// - Characters 0 to 2 and 3 to 5: a swimming turtle, two pictures
// - Characters 6 and 7: the first two of the three of a turtle half under water
// The third one and the turtle that is fully under water follow in data__turtle_char_rest_list.
//----------------------------------------------------------------------------------------------------------------------
data__turtle_char_list:
    // a swimming turtle, first picture:
    //       oo        oooo
    //     oooo          oooo
    //         oooo######  oo
    //         oo##########oo
    //         ##############
    //   oooo  ################
    //   oooooooo##############
    //   oooooooo##############
    //   oooo  ################
    //         ##############
    //         oo##########oo
    //         oooo######  oo
    //     oooo          oooo
    //       oo        oooo
    .byte %01010101                     // --------   shape 0: top right
    .byte %10010101                     // oo------
    .byte %10100101                     // oooo----
    .byte %01100101                     // --oo----
    .byte %11100101                     // ##oo----
    .byte %11110101                     // ####----
    .byte %11111101                     // ######--
    .byte %11111101                     // ######--
    .byte %01010101                     // --------   shape 1: top middle
    .byte %01010110                     // ------oo
    .byte %01010101                     // --------
    .byte %10111111                     // oo######
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %01010101                     // --------   shape 2: top left
    .byte %01011001                     // ----oo--
    .byte %01101001                     // --oooo--
    .byte %01010110                     // ------oo
    .byte %01010110                     // ------oo
    .byte %01010111                     // ------##
    .byte %10100111                     // oooo--##
    .byte %10101010                     // oooooooo
    // a swimming turtle, second picture:
    //             oooo        oo
    //             oo        oooo
    //           oo######  oo
    //           ##########oo
    //         ##############
    //   oooo  ################
    //   oooooooo##############
    //   oooooooo##############
    //   oooo  ################
    //         ##############
    //           ##########oo
    //           oo######  oo
    //             oo        oooo
    //             oooo        oo
    .byte %01010101                     // --------   shape 3: top right
    .byte %01010110                     // ------oo
    .byte %01011010                     // ----oooo
    .byte %01100101                     // --oo----
    .byte %11100101                     // ##oo----
    .byte %11110101                     // ####----
    .byte %11111101                     // ######--
    .byte %11111101                     // ######--
    .byte %01010101                     // --------   shape 4: top middle
    .byte %01101001                     // --oooo--
    .byte %01100101                     // --oo----
    .byte %10111111                     // oo######
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %01010101                     // --------   shape 5: top left
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010111                     // ------##
    .byte %10100111                     // oooo--##
    .byte %10101010                     // oooooooo
    // a turtle half under water:
    //             ####
    //             ####
    //           ##########
    //           ############
    //           ############
    //           ############
    //           ############
    //           ##########
    //             ####
    //             ####
    .byte %01010101                     // --------   shape 6: top right
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %11010101                     // ##------
    .byte %11110101                     // ####----
    .byte %11110101                     // ####----
    .byte %01010101                     // --------   shape 7: top middle
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01111101                     // --####--
    .byte %01111101                     // --####--
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########

//----------------------------------------------------------------------------------------------------------------------
// Multicolor characters of 8 bytes each, top row first, which continue data__turtle_char_list. Set-up copies them into
// the first character set with an upside-down copy as the lower screen row; data__graphics_block_list holds the address
// of each picture.
// - Character 0: the last of the three of a turtle half under water
// - Characters 1 to 3: a turtle fully under water
//----------------------------------------------------------------------------------------------------------------------
data__turtle_char_rest_list:
    .byte %01010101                     // --------   shape 0: top left
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    // a turtle fully under water:
    //             ....
    //
    //
    //             ....
    //
    //     ..                ..
    //
    //
    //     ..                ..
    //
    //             ....
    //
    //
    //             ....
    .byte %01010101                     // --------   shape 1: top right
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010001                     // ----..--
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 2: top middle
    .byte %01000001                     // --....--
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01000001                     // --....--
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 3: top left
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01000101                     // --..----
    .byte %01010101                     // --------

//----------------------------------------------------------------------------------------------------------------------
// Multicolor characters of a log, 8 bytes each: the upper of its two screen rows. Set-up copies them as one group into
// the first character set with an upside-down copy as the lower row.
// - 0: the left end
// - 1 to 3: middle pieces; draw_log repeats the second one to make a log longer
// - 4: the right end
//----------------------------------------------------------------------------------------------------------------------
data__log_char_list:
    // a log with one middle piece:
    //         oooooo  oooooo  oooo  oooooo##
    //       oooo##oooooo##oooooooooooooo######
    //       oooo##oooooo##oooooooooooooo######
    //     oooooooo##oooooo##oooo####oo####oo####
    //     oooooooooooooooooooooooooooo##oooooo##
    //     oo####oooo####oooo####oooo####oooooo##
    //     oooooooooooooooooooooooooooo##oo##oo##
    //     oooooooooooooooooooooooooooo##oo##oo##
    //     oo####oooo####oooo####oooo####oooooo##
    //     oooooooooooooooooooooooooooo##oooooo##
    //     oooooooo##oooooo##oooo####oo####oo####
    //       oooo##oooooo##oooooooooooooo######
    //       oooo##oooooo##oooooooooooooo######
    //         oooooo  oooooo  oooo  oooooo##
    .byte %01010101                     // --------   shape 0: top, column 1
    .byte %01010110                     // ------oo
    .byte %01011010                     // ----oooo
    .byte %01011010                     // ----oooo
    .byte %01101010                     // --oooooo
    .byte %01101010                     // --oooooo
    .byte %01101111                     // --oo####
    .byte %01101010                     // --oooooo
    .byte %01010101                     // --------   shape 1: top, column 2
    .byte %10100110                     // oooo--oo
    .byte %11101010                     // ##oooooo
    .byte %11101010                     // ##oooooo
    .byte %10111010                     // oo##oooo
    .byte %10101010                     // oooooooo
    .byte %10101111                     // oooo####
    .byte %10101010                     // oooooooo
    .byte %01010101                     // --------   shape 2: top, column 3
    .byte %10100110                     // oooo--oo
    .byte %11101010                     // ##oooooo
    .byte %11101010                     // ##oooooo
    .byte %10111010                     // oo##oooo
    .byte %10101010                     // oooooooo
    .byte %10101111                     // oooo####
    .byte %10101010                     // oooooooo
    .byte %01010101                     // --------   shape 3: top, column 4
    .byte %10011010                     // oo--oooo
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %11111011                     // ####oo##
    .byte %10101011                     // oooooo##
    .byte %10101111                     // oooo####
    .byte %10101011                     // oooooo##
    .byte %01010101                     // --------   shape 4: top, column 5
    .byte %10110101                     // oo##----
    .byte %11111101                     // ######--
    .byte %11111101                     // ######--
    .byte %11101111                     // ##oo####
    .byte %10101011                     // oooooo##
    .byte %10101011                     // oooooo##
    .byte %10111011                     // oo##oo##

//----------------------------------------------------------------------------------------------------------------------
// Characters of the four road vehicles, 8 bytes each: the upper of their two screen rows. Set-up copies each vehicle
// into the second character set with an upside-down copy as the lower row; data__graphics_block_list holds the address
// of each vehicle.
// - Characters 0 to 7: a lorry with its cab at the right, for lane 5
// - Characters 8 to 11: a racing car, for lane 6
// - Characters 12 to 15: a bulldozer with its blade at the right, for lane 7
// - Characters 16 to 19: a car, for lane 8
//----------------------------------------------------------------------------------------------------------------------
data__road_vehicle_shape_list:
    // a lorry, running right:
    //       oooooooo                          oooooooo        oooo
    //       oooooooo                          oooooooo      ########
    //   ##################################################  ########--
    //   ##################################################  ########--
    //   ##################################################--########--
    //   ##################################################--########--
    //   ##################################################--########--
    //   ##################################################--########--
    //   ##################################################  ########--
    //   ##################################################  ########--
    //       oooooooo                          oooooooo      ########
    //       oooooooo                          oooooooo        oooo
    .byte %00000000                     // ........   shape 0: top, column 1
    .byte %00000000                     // ........
    .byte %00001010                     // ....oooo
    .byte %00001010                     // ....oooo
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 1: top, column 2
    .byte %00000000                     // ........
    .byte %10100000                     // oooo....
    .byte %10100000                     // oooo....
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 2: top, column 3
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 3: top, column 4
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 4: top, column 5
    .byte %00000000                     // ........
    .byte %00000010                     // ......oo
    .byte %00000010                     // ......oo
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 5: top, column 6
    .byte %00000000                     // ........
    .byte %10101000                     // oooooo..
    .byte %10101000                     // oooooo..
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 6: top, column 7
    .byte %00000000                     // ........
    .byte %00000010                     // ......oo
    .byte %00001111                     // ....####
    .byte %11001111                     // ##..####
    .byte %11001111                     // ##..####
    .byte %11011111                     // ##--####
    .byte %11011111                     // ##--####
    .byte %00000000                     // ........   shape 7: top, column 8
    .byte %00000000                     // ........
    .byte %10000000                     // oo......
    .byte %11110000                     // ####....
    .byte %11110100                     // ####--..
    .byte %11110100                     // ####--..
    .byte %11110100                     // ####--..
    .byte %11110100                     // ####--..
    // a racing car, running left:
    //                           oooooooo
    //         oooooooooo        oooooooo
    //         oooooooooo        oooooooo
    //           oooooo            oooo
    //       ##########################
    //     ##########--########------####
    //   ##########--##########oo##oo####
    //   ##########--##########oo##oo####
    //     ##########--########------####
    //       ##########################
    //           oooooo            oooo
    //         oooooooooo        oooooooo
    //         oooooooooo        oooooooo
    //                           oooooooo
    .byte %00000000                     // ........   shape 8: top, column 4
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %00101000                     // ..oooo..
    .byte %11111100                     // ######..
    .byte %01011111                     // ----####
    .byte %11101111                     // ##oo####
    .byte %00000000                     // ........   shape 9: top, column 3
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########
    .byte %11111101                     // ######--
    .byte %11111110                     // ######oo
    .byte %00000000                     // ........   shape 10: top, column 2
    .byte %00000000                     // ........
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %10101000                     // oooooo..
    .byte %11111111                     // ########
    .byte %11110111                     // ####--##
    .byte %11011111                     // ##--####
    .byte %00000000                     // ........   shape 11: top, column 1
    .byte %00000000                     // ........
    .byte %00000010                     // ......oo
    .byte %00000010                     // ......oo
    .byte %00000000                     // ........
    .byte %00001111                     // ....####
    .byte %00111111                     // ..######
    .byte %11111111                     // ########
    // a bulldozer, running right:
    //       oo##oo##oo##oo        ####
    //       oo##oo##oo##oo        ##
    //         ####  ####        --####
    //         ####  ####      ----##
    //       ##################--  ####
    //     ##########--########    ##
    //     ##########------####    ####
    //     ##########------####    ####
    //     ##########--########    ##
    //       ##################--  ####
    //         ####  ####      ----##
    //         ####  ####        --####
    //       oo##oo##oo##oo        ##
    //       oo##oo##oo##oo        ####
    .byte %00000000                     // ........   shape 12: top, column 1
    .byte %00001011                     // ....oo##
    .byte %00001011                     // ....oo##
    .byte %00000011                     // ......##
    .byte %00000011                     // ......##
    .byte %00001111                     // ....####
    .byte %00111111                     // ..######
    .byte %00111111                     // ..######
    .byte %00000000                     // ........   shape 13: top, column 2
    .byte %10111011                     // oo##oo##
    .byte %10111011                     // oo##oo##
    .byte %11001111                     // ##..####
    .byte %11001111                     // ##..####
    .byte %11111111                     // ########
    .byte %11110111                     // ####--##
    .byte %11110101                     // ####----
    .byte %00000000                     // ........   shape 14: top, column 3
    .byte %10000000                     // oo......
    .byte %10000000                     // oo......
    .byte %00000000                     // ........
    .byte %00000001                     // ......--
    .byte %11111101                     // ######--
    .byte %11111100                     // ######..
    .byte %01111100                     // --####..
    .byte %00000000                     // ........   shape 15: top, column 4
    .byte %00111100                     // ..####..
    .byte %00110000                     // ..##....
    .byte %01111100                     // --####..
    .byte %01110000                     // --##....
    .byte %00111100                     // ..####..
    .byte %00110000                     // ..##....
    .byte %00111100                     // ..####..
    // a car, running left:
    //         oooo          oooooo
    //         oooo          oooooo
    //       --########----##########
    //     --########################
    //     --######--########------##--
    //     --######--########------##
    //     --######--########------##
    //     --######--########------##--
    //     --########################
    //       --########----##########
    //         oooo          oooooo
    //         oooo          oooooo
    .byte %00000000                     // ........   shape 16: top, column 4
    .byte %00000000                     // ........
    .byte %10000000                     // oo......
    .byte %10000000                     // oo......
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %01110100                     // --##--..
    .byte %01110000                     // --##....
    .byte %00000000                     // ........   shape 17: top, column 3
    .byte %00000000                     // ........
    .byte %00001010                     // ....oooo
    .byte %00001010                     // ....oooo
    .byte %01111111                     // --######
    .byte %11111111                     // ########
    .byte %11110101                     // ####----
    .byte %11110101                     // ####----
    .byte %00000000                     // ........   shape 18: top, column 2
    .byte %00000000                     // ........
    .byte %10000000                     // oo......
    .byte %10000000                     // oo......
    .byte %11111101                     // ######--
    .byte %11111111                     // ########
    .byte %11011111                     // ##--####
    .byte %11011111                     // ##--####
    .byte %00000000                     // ........   shape 19: top, column 1
    .byte %00000000                     // ........
    .byte %00000010                     // ......oo
    .byte %00000010                     // ......oo
    .byte %00000111                     // ....--##
    .byte %00011111                     // ..--####
    .byte %00011111                     // ..--####
    .byte %00011111                     // ..--####

//----------------------------------------------------------------------------------------------------------------------
// Nineteen characters of 8 bytes each. Set-up copies these and the first 28 of data__opening_picture_char_list in one
// go to the first character set, as codes 36 to 82.
// - 0 to 11: a crocodile without its head, in pairs: the upper half of a column and then the lower half
// - 12 and 13: plain water, the crocodile's last column
// - 14: bricks, for the middle bank
// - 15: a nearly solid block, for the far bank
// - 16 to 18: the left, middle and right of an empty opening in the far bank
//----------------------------------------------------------------------------------------------------------------------
data__river_and_bank_char_list:
    // a crocodile without its head, the middle piece once:
    //                                             oo
    //                       oo      oo          oooooo
    //                     oooooo  oooooo      oooo##oooo
    //               oo  oooooooooooooooooooooooooo##oooo
    //               oooooooooo##oooooo######oooooooooooo
    //       oo    oooooooooooooooooooooooooooooooooooooo
    //     oo##oooooooo##oo##oooooo##oooooooo####oooooo##
    //   oooooooooooooooooooooooooooooooooooooooooooooooo
    //                 oooo                  oooooo
    //                 oooo                  oooo
    //               oooo                  oooo
    .byte %01010101                     // --------   shape 0: top, column 1
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01011001                     // ----oo--   shape 1: bottom, column 1
    .byte %01101110                     // --oo##oo
    .byte %10101010                     // oooooooo
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 2: top, column 2
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01011001                     // ----oo--
    .byte %01011010                     // ----oooo
    .byte %01101010                     // --oooooo   shape 3: bottom, column 2
    .byte %10101011                     // oooooo##
    .byte %10101010                     // oooooooo
    .byte %01010110                     // ------oo
    .byte %01010110                     // ------oo
    .byte %01011010                     // ----oooo
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 4: top, column 3
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01011001                     // ----oo--
    .byte %01101010                     // --oooooo
    .byte %10101010                     // oooooooo
    .byte %10101011                     // oooooo##
    .byte %10101010                     // oooooooo   shape 5: bottom, column 3
    .byte %10111010                     // oo##oooo
    .byte %10101010                     // oooooooo
    .byte %10010101                     // oo------
    .byte %10010101                     // oo------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 6: top, column 4
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01011001                     // ----oo--
    .byte %01101010                     // --oooooo
    .byte %10101010                     // oooooooo
    .byte %10101011                     // oooooo##
    .byte %10101010                     // oooooooo   shape 7: bottom, column 4
    .byte %10111010                     // oo##oooo
    .byte %10101010                     // oooooooo
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 8: top, column 5
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010110                     // ------oo
    .byte %10101010                     // oooooooo
    .byte %11111010                     // ####oooo
    .byte %10101010                     // oooooooo   shape 9: bottom, column 5
    .byte %10101111                     // oooo####
    .byte %10101010                     // oooooooo
    .byte %01011010                     // ----oooo
    .byte %01011010                     // ----oooo
    .byte %01101001                     // --oooo--
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 10: top, column 6
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01100101                     // --oo----
    .byte %10101001                     // oooooo--
    .byte %10111010                     // oo##oooo
    .byte %10111010                     // oo##oooo
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo   shape 11: bottom, column 6
    .byte %10101011                     // oooooo##
    .byte %10101010                     // oooooooo
    .byte %10010101                     // oo------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 12
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------   shape 13
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %00000000                     // ........   shape 14
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %00000000                     // ........
    .byte %11001111                     // ##..####
    .byte %11001111                     // ##..####
    .byte %11001111                     // ##..####
    .byte %11111111                     // ########   shape 15
    .byte %11101111                     // ##oo####
    .byte %11111111                     // ########
    .byte %10111111                     // oo######
    .byte %11111110                     // ######oo
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11101111                     // ##oo####
    // the top of an empty opening in the far bank:
    //   ########################
    //   ##oo######    ######oo##
    //   ######            ######
    //   oo##                ##oo
    //   ####                ####
    //   ##                    ##
    .byte %11111111                     // ########   shape 16: left
    .byte %11101111                     // ##oo####
    .byte %11111100                     // ######..
    .byte %10110000                     // oo##....
    .byte %11110000                     // ####....
    .byte %11000000                     // ##......
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 17: middle
    .byte %11000011                     // ##....##
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 18: right
    .byte %11111011                     // ####oo##
    .byte %00111111                     // ..######
    .byte %00001110                     // ....##oo
    .byte %00001111                     // ....####
    .byte %00000011                     // ......##
    .byte %00000000                     // ........
    .byte %00000000                     // ........

//----------------------------------------------------------------------------------------------------------------------
// Thirty characters of 8 bytes each. Set-up copies the first 28, together with data__river_and_bank_char_list before
// them, to the first character set, and the last three to the second set.
// - 0 to 23: four pictures for an opening in the far bank, 6 characters each, a column at a time: a frog that got home,
//   a bonus, and a crocodile coming in and all the way in
// - 24 to 27: a full, three-quarter, half and quarter piece of the TIME bar
// - 28: a solid block, for the bottom two rows
// - 29: bricks, for the middle bank
// The bricks have the code 50 in both sets, because the screen changes from one set to the other in the middle bank.
// Character 27 goes to the second set only to fill the code that puts them there.
//----------------------------------------------------------------------------------------------------------------------
data__opening_picture_char_list:
    // a frog that got home:
    //   ########################
    //   ##  ######    ######  ##
    //   ######            ######
    //     ##   ##      ##   ##
    //   #### ######  ###### ####
    //   ##   ##  ##  ##  ##   ##
    //        ##############
    //         ############
    //    #### ### #### ### ####
    //    ####  ###    ###  ####
    //    ##### ########## #####
    //    ######################
    //     ####################
    //     #### ###    ### ####
    //      #######    #######
    //       ######    ######
    .byte %11111111                     // ########   shape 0: top left
    .byte %11001111                     // ##..####
    .byte %11111100                     // ######..
    .byte %00110001                     // ..##...#
    .byte %11110111                     // ####.###
    .byte %11000110                     // ##...##.
    .byte %00000111                     // .....###
    .byte %00000011                     // ......##
    .byte %01111011                     // .####.##   shape 1: bottom left
    .byte %01111001                     // .####..#
    .byte %01111101                     // .#####.#
    .byte %01111111                     // .#######
    .byte %00111111                     // ..######
    .byte %00111101                     // ..####.#
    .byte %00011111                     // ...#####
    .byte %00001111                     // ....####
    .byte %11111111                     // ########   shape 2: top middle
    .byte %11000011                     // ##....##
    .byte %00000000                     // ........
    .byte %10000001                     // #......#
    .byte %11100111                     // ###..###
    .byte %01100110                     // .##..##.
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %10111101                     // #.####.#   shape 3: bottom middle
    .byte %11000011                     // ##....##
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11000011                     // ##....##
    .byte %11000011                     // ##....##
    .byte %11000011                     // ##....##
    .byte %11111111                     // ########   shape 4: top right
    .byte %11110011                     // ####..##
    .byte %00111111                     // ..######
    .byte %10001100                     // #...##..
    .byte %11101111                     // ###.####
    .byte %01100011                     // .##...##
    .byte %11100000                     // ###.....
    .byte %11000000                     // ##......
    .byte %11011110                     // ##.####.   shape 5: bottom right
    .byte %10011110                     // #..####.
    .byte %10111110                     // #.#####.
    .byte %11111110                     // #######.
    .byte %11111100                     // ######..
    .byte %10111100                     // #.####..
    .byte %11111000                     // #####...
    .byte %11110000                     // ####....
    // the bonus in an opening:
    //   ########################
    //   ##oo######    ######oo##
    //   ######            ######
    //   oo##        ------  ####
    //   ####      --------  ####
    //   ##      ----------    ##
    //         ----------
    //       oo------oooo
    //     --oooooooooooooo
    //     oooooooooooooooo
    //     --oooo----oooo
    //       oo----------
    //           ----------
    //             --------
    //               ------
    .byte %11111111                     // ########   shape 6: top left
    .byte %11101111                     // ##oo####
    .byte %11111100                     // ######..
    .byte %10110000                     // oo##....
    .byte %11110000                     // ####....
    .byte %11000000                     // ##......
    .byte %00000001                     // ......--
    .byte %00001001                     // ....oo--
    .byte %00011010                     // ..--oooo   shape 7: bottom left
    .byte %00101010                     // ..oooooo
    .byte %00011010                     // ..--oooo
    .byte %00001001                     // ....oo--
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 8: top middle
    .byte %11000011                     // ##....##
    .byte %00000000                     // ........
    .byte %00000101                     // ....----
    .byte %00010101                     // ..------
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %01011010                     // ----oooo
    .byte %10101010                     // oooooooo   shape 9: bottom middle
    .byte %10101010                     // oooooooo
    .byte %01011010                     // ----oooo
    .byte %01010101                     // --------
    .byte %01010101                     // --------
    .byte %00010101                     // ..------
    .byte %00000101                     // ....----
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 10: top right
    .byte %11111011                     // ####oo##
    .byte %00111111                     // ..######
    .byte %01001111                     // --..####
    .byte %01001111                     // --..####
    .byte %01000011                     // --....##
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %10000000                     // oo......   shape 11: bottom right
    .byte %10000000                     // oo......
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %01000000                     // --......
    .byte %01000000                     // --......
    .byte %01000000                     // --......
    .byte %00000000                     // ........
    // a crocodile coming into an opening:
    //   ########################
    //   ##oo######    ######oo##
    //   ######            ######
    //   oo##                ####
    //   ####                ####
    //   ##                    ##
    //
    //
    //               oo
    //   oo        oo--oo
    //   oooooooooooooooo
    //   oooooooooooooooo
    //   ----------------
    //   oooooooooooooooo
    //               oooo
    .byte %11111111                     // ########   shape 12: top left
    .byte %11101111                     // ##oo####
    .byte %11111100                     // ######..
    .byte %10110000                     // oo##....
    .byte %11110000                     // ####....
    .byte %11000000                     // ##......
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........   shape 13: bottom left
    .byte %10000000                     // oo......
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %01010101                     // --------
    .byte %10101010                     // oooooooo
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 14: top middle
    .byte %11000011                     // ##....##
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00001000                     // ....oo..   shape 15: bottom middle
    .byte %00100110                     // ..oo--oo
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %01010101                     // --------
    .byte %10101010                     // oooooooo
    .byte %00001010                     // ....oooo
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 16: top right
    .byte %11111011                     // ####oo##
    .byte %00111111                     // ..######
    .byte %00001111                     // ....####
    .byte %00001111                     // ....####
    .byte %00000011                     // ......##
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........   shape 17: bottom right
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    // a crocodile all the way in an opening:
    //   ########################
    //   ##oo######    ######oo##
    //   ######            ######
    //   oo##                ####
    //   ####                ####
    //   ##                  oo##
    //     oo              oooooo
    //   oooooo          oooo--oo
    //   oo--oooo      oooooooooo
    //   oo--oooooooooooo--  --
    //   oooooooooooooo
    //   oooooooooo  --
    //   oooooo------  --  --  --
    //   oooooooooooooooooooooooo
    //   oo                  oooo
    .byte %11111111                     // ########   shape 18: top left
    .byte %11101111                     // ##oo####
    .byte %11111100                     // ######..
    .byte %10110000                     // oo##....
    .byte %11110000                     // ####....
    .byte %11000000                     // ##......
    .byte %00100000                     // ..oo....
    .byte %10101000                     // oooooo..
    .byte %10011010                     // oo--oooo   shape 19: bottom left
    .byte %10011010                     // oo--oooo
    .byte %10101010                     // oooooooo
    .byte %10101010                     // oooooooo
    .byte %10101001                     // oooooo--
    .byte %10101010                     // oooooooo
    .byte %10000000                     // oo......
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 20: top middle
    .byte %11000011                     // ##....##
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00000010                     // ......oo   shape 21: bottom middle
    .byte %10101010                     // oooooooo
    .byte %10101000                     // oooooo..
    .byte %10000100                     // oo..--..
    .byte %01010001                     // ----..--
    .byte %10101010                     // oooooooo
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 22: top right
    .byte %11111011                     // ####oo##
    .byte %00111111                     // ..######
    .byte %00001111                     // ....####
    .byte %00001111                     // ....####
    .byte %00001011                     // ....oo##
    .byte %00101010                     // ..oooooo
    .byte %10100110                     // oooo--oo
    .byte %10101010                     // oooooooo   shape 23: bottom right
    .byte %01000100                     // --..--..
    .byte %00000000                     // ........
    .byte %00000000                     // ........
    .byte %00010001                     // ..--..--
    .byte %10101010                     // oooooooo
    .byte %00001010                     // ....oooo
    .byte %00000000                     // ........
    .byte %11111111                     // ########   shape 24
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111100                     // ######..   shape 25
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11110000                     // ####....   shape 26
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %11110000                     // ####....
    .byte %11000000                     // ##......   shape 27
    .byte %11000000                     // ##......
    .byte %11000000                     // ##......
    .byte %11000000                     // ##......
    .byte %11000000                     // ##......
    .byte %11000000                     // ##......
    .byte %11000000                     // ##......
    .byte %11000000                     // ##......
    .byte %11111111                     // ########   shape 28
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %11111111                     // ########
    .byte %00000000                     // ........   shape 29
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %11111100                     // ######..
    .byte %00000000                     // ........
    .byte %11001111                     // ##..####
    .byte %11001111                     // ##..####
    .byte %11001111                     // ##..####
