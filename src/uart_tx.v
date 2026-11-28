module uart_tx (
    data,
    rst_n,
    clk,
    start,
    tx,
    busy
);

    input [7:0] data;
    input rst_n;
    input clk;
    input start;
    output tx;
    output busy;

    wire [7:0] _20;
    wire [6:0] _40;
    wire gnd;
    wire [7:0] _41;
    wire [3:0] _35;
    wire _36;
    wire _37;
    wire [3:0] _32;
    wire _33;
    wire _34;
    wire _38;
    wire [7:0] _42;
    wire [7:0] _43;
    wire [7:0] _44;
    wire [7:0] _45;
    wire [7:0] _46;
    wire [7:0] _3;
    reg [7:0] _21;
    wire _70;
    wire [3:0] _68;
    wire _69;
    wire _71;
    wire [3:0] _66;
    wire _67;
    wire _72;
    wire _14;
    wire [3:0] _48;
    wire [3:0] _49;
    wire [3:0] _50;
    wire [3:0] _51;
    wire [3:0] _53;
    wire [3:0] _4;
    reg [3:0] _29;
    wire _31;
    wire _62;
    wire [3:0] _25;
    wire vdd;
    wire _13;
    wire [3:0] _55;
    wire [3:0] _57;
    wire [3:0] _58;
    wire [3:0] _60;
    wire [3:0] _7;
    reg [3:0] _24;
    wire _26;
    wire _63;
    wire _64;
    wire _17;
    wire _18;
    wire _65;
    wire _9;
    reg _16;
    wire _73;
    wire _10;
    assign _20 = 8'b00000000;
    assign _40 = _21[7:1];
    assign gnd = 1'b0;
    assign _41 = { gnd,
                   _40 };
    assign _35 = 4'b1000;
    assign _36 = _35 < _29;
    assign _37 = ~ _36;
    assign _32 = 4'b0001;
    assign _33 = _29 < _32;
    assign _34 = ~ _33;
    assign _38 = _34 & _37;
    assign _42 = _38 ? _41 : _21;
    assign _43 = _31 ? _21 : _42;
    assign _44 = _26 ? _43 : _21;
    assign _45 = _16 ? _44 : _21;
    assign _46 = _18 ? data : _45;
    assign _3 = _46;
    always @(posedge clk) begin
        if (_13)
            _21 <= _20;
        else
            _21 <= _3;
    end
    assign _70 = _21[0:0];
    assign _68 = 4'b1001;
    assign _69 = _29 == _68;
    assign _71 = _69 ? vdd : _70;
    assign _66 = 4'b0000;
    assign _67 = _29 == _66;
    assign _72 = _67 ? gnd : _71;
    assign _14 = 1'b0;
    assign _48 = _29 + _32;
    assign _49 = _31 ? _29 : _48;
    assign _50 = _26 ? _49 : _29;
    assign _51 = _16 ? _50 : _29;
    assign _53 = _18 ? _66 : _51;
    assign _4 = _53;
    always @(posedge clk) begin
        if (_13)
            _29 <= _66;
        else
            _29 <= _4;
    end
    assign _31 = _29 == _68;
    assign _62 = _31 ? _14 : _16;
    assign _25 = 4'b1111;
    assign vdd = 1'b1;
    assign _13 = ~ rst_n;
    assign _55 = _24 + _32;
    assign _57 = _26 ? _66 : _55;
    assign _58 = _16 ? _57 : _24;
    assign _60 = _18 ? _66 : _58;
    assign _7 = _60;
    always @(posedge clk) begin
        if (_13)
            _24 <= _66;
        else
            _24 <= _7;
    end
    assign _26 = _24 == _25;
    assign _63 = _26 ? _62 : _16;
    assign _64 = _16 ? _63 : _16;
    assign _17 = ~ _16;
    assign _18 = start & _17;
    assign _65 = _18 ? vdd : _64;
    assign _9 = _65;
    always @(posedge clk) begin
        if (_13)
            _16 <= _14;
        else
            _16 <= _9;
    end
    assign _73 = _16 ? _72 : vdd;
    assign _10 = _73;
    assign tx = _10;
    assign busy = _16;

endmodule
