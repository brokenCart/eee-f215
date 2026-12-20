// Part A: write module sensor_vote here.
module sensor_vote (input a, b, c, output f, m);
    wire n1, n2, n3, n4, n5;

    and g1 (n1, a, b);
    and g2 (n2, b, c);
    and g3 (n3, c, a);
    or g4 (m, n1, n2, n3);
    
    xor g5 (n4, a, b);
    xor g6 (n5, b, c);
    or g7 (f, n4, n5);
endmodule