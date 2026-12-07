module array_methods_tb();

    int dyn_arr1[];
    int dyn_arr2[] = '{9,1,8,3,4,4};

    initial begin

        $display("%p", dyn_arr2);

        dyn_arr1 = new[6];
        

        foreach(dyn_arr1[i])
            dyn_arr1[i] = i;
         $display("arr1 = %p, arr1_size= %0d", dyn_arr1, dyn_arr1.size());

         dyn_arr1.delete();
         $display("arr1 = %p, arr1_size= %0d", dyn_arr1, dyn_arr1.size());

         dyn_arr2.reverse();
         $display("arr2_reversed = %p", dyn_arr2);

         dyn_arr2.sort();
         $display("arr2_sorted = %p", dyn_arr2);

         dyn_arr2.rsort();
         $display("arr2_reverse_sorted = %p", dyn_arr2);

         dyn_arr2.shuffle();
         $display("arr2_shuffled = %p", dyn_arr2);






        

       
    end

endmodule