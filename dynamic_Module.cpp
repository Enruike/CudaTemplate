#include "dynamic_Module.h"
/**
 * Funcion Principal del Programa
 */
int main(int argc, char *argv[]){
    dynamic_Module *a_dynamic_module;

    if(argc == 2){
         a_dynamic_module = new dynamic_Module("options.txt", atof(argv[1]));
    }else{ 
        a_dynamic_module = new dynamic_Module("options.txt");
    }
    a_dynamic_module->short_Time_Dynamic();
    a_dynamic_module->mid_Time_Dynamic(10, 1010);
    a_dynamic_module->long_Time_Dynamic();

    delete a_dynamic_module;
    return 1;
}