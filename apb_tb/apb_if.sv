
interface apb_if(input clock);
  
  logic pclk;
  logic presetn;
  logic psel;
  logic penable;
  logic pwrite;
  logic pready;
  logic pslverr;
  logic [31:0] paddr;
  logic [31:0] pwdata;
  logic [31:0] prdata;
  
  
  clocking apb_drv_cb@(posedge clock);
    default input #1 output #1;
    
    output presetn;
    output psel;
    output penable;
    output pwrite;
    output paddr;
    output pwdata;
    
  endclocking
  
  clocking apb_mon_cb@(posedge clock);
    default input #1 output #1;
    
    input presetn;
    input psel;
    input penable;
    input pwrite;
    input pready;
    input pslverr;
    input paddr;
    input pwdata;
    input prdata;
    
  endclocking
  
//  modport APB_DRV_MP (clocking apb_drv_cb);
  //  modport APB_MON_MP (clocking apb_mon_cb); 
      
      endinterface
  