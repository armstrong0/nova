all: view

view: front_panel.v nova_tb.v
	iverilog -g2012 -DSIM  nova_tb.v ../nova.v -o front.o
	vvp front.o
	gtkwave front.vcd panel.gtkw 

clean:
	rm *.o
	rm *.vcd

