// Part A: write module level_enc here.
module level_enc (input l, m, h, output q1, q0, e);
    wire w1, w2, w3, w4;
    
    and g1 (q1, l, m);
    xor g2 (q0, l, m, h);

    not g3 (w1, l);
    and g4 (w2, m, w1);

    not g5 (w3, m);
    and g6 (w4, h, w3);

    or g7 (e, w2, w4);
endmodule