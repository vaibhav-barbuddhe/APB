
class apb_xtn extends uvm_sequence_item;
  
  `uvm_object_utils(apb_xtn)
  
  rand logic [31:0] Paddr;  
  rand logic [31:0] Pwdata;       
  logic [31:0] Prdata;
 // rand logic Pslverr;
  rand logic Pwrite;
       logic Presetn;
  rand logic Pselx;
   logic Penable;
   logic Pready;
   bit Pslverr;
  
  
  extern function new(string name ="apb_xtn");
    extern function void do_print(uvm_printer printer);
    endclass
    
      function apb_xtn::new(string name = "apb_xtn");
        super.new(name);
      endfunction
      
      function void apb_xtn::do_print(uvm_printer printer);
        super.do_print(printer);
        
        printer.print_field("PADDR",  this.Paddr,  32, UVM_HEX);
        printer.print_field("PWDATA", this.Pwdata, 32, UVM_HEX);
        printer.print_field("PRDATA", this.Prdata, 32, UVM_HEX);
        printer.print_field("PWRITE", this.Paddr,   1, UVM_BIN);
        printer.print_field("PSELX",  this.Pselx,   1, UVM_HEX);
        printer.print_field("PENABLE",this.Penable, 1, UVM_BIN);
        printer.print_field("PSLVERR",this.Pslverr, 1, UVM_BIN); 
        printer.print_field("PREADY",this.Penable, 1, UVM_BIN);
        
      endfunction
        
    