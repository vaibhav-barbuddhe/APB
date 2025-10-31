
class apb_seqs extends uvm_sequence#(apb_xtn);
  `uvm_object_utils(apb_seqs)
  
//  logic [31:0] paddr;
//  logic        pwrite;
  
  extern function new(string name = "apb_seqs");
    
    endclass
    
    function apb_seqs::new(string name = "apb_seqs");
      super.new(name);
    endfunction
    
    
    
    ////Sequence for Read & Write Operation/////
    
    class read_write_op extends apb_seqs;
      `uvm_object_utils(read_write_op)
      
      function new(string name = "read_write_op");
        super.new(name);
      endfunction
      
     virtual task body();
        repeat(10)
          begin
            req = apb_xtn::type_id::create("req");
            start_item(req);
            
            assert(req.randomize() with {Pwrite == 1'b1; Paddr[31:0] inside {32'h00, 32'h08, 32'h10, 32'h14};}); 
            //reg h00, h08, h10, h14 supports both read and write operation
            
            finish_item(req);
         //   paddr = req.Paddr;
         //   pwrite = req.Pwrite;
            
            #50;
            start_item(req);
            req.Pwrite = 0;
            finish_item(req);
            
         //   paddr = req.Paddr;
          //  pwrite = req.Pwrite;
            
            #50;
          end
      endtask
    endclass
    
    
    
    ///// Read-only Operation////
    
    class read_only_op extends apb_seqs;
      `uvm_object_utils(read_only_op)

      function new(string name = "read_only_op");
        super.new(name);
      endfunction
      
      virtual task body();
        repeat(10)
          begin
            req = apb_xtn::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {req.Pwrite == 1'b0; req.Paddr[31:0] == 32'h04;}); //reg h04 is read-only
              finish_item(req);
            
        //    paddr = req.Paddr;
         //   pwrite = req.Pwrite;
          end
      endtask
    endclass
      
    
    /////Write-only Operation//////
    
    class write_only_op extends apb_seqs;
      `uvm_object_utils(write_only_op)
      
      function new(string name = "write_only_op");
        super.new(name);
      endfunction
      
      virtual task body();
        repeat(5)
        begin
          req = apb_xtn::type_id::create("req");
          start_item(req);
          assert(req.randomize() with {req.Pwrite == 1'b1; req.Paddr[31:0] == 32'h0c;});
          finish_item(req);
          
       //   paddr = req.Paddr;
       //     pwrite = req.Pwrite;
        end
      endtask
    endclass
    
    /////writing into read-only register ,will get PSLVERR/////
    
    class write_in_read extends apb_seqs;
      `uvm_object_utils(write_in_read)
      
      function new(string name = "write_in_read");
        super.new(name);
      endfunction
      
      virtual task body();
        repeat(5)
          begin
            req = apb_xtn::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {req.Pwrite == 1'b1; req.Paddr[31:0] == 32'h04;});
            finish_item(req);
          end
      endtask
    endclass
    
    
    ////Reading from write-only register, will get PSLVERR//////
    
    class read_from_write extends apb_seqs;
      `uvm_object_utils(read_from_write)
      
      function new(string name = "read_from_write");
        super.new(name);
      endfunction
      
      virtual task body();
        repeat(5)
        begin
          req = apb_xtn::type_id::create("req");
          start_item(req);
          assert(req.randomize() with {req.Pwrite == 1'b0; req.Paddr[31:0] == 32'h0c;});
          finish_item(req);
      //    paddr = req.Paddr;
      //    pwrite = req.Pwrite;
          
        end
      endtask
    endclass
    
    
       
    
          
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    