#include "static_Variables.h"

static_Variables::static_Variables(const DynamicParams& p) {
    this->kMax = p.kMax;
    this->deltaK = p.deltaK;
    this->kas = this->kMax / this->deltaK;
    this->phi = p.phi;
    this->deltaT = p.deltaT;
    this->skMax = p.skMax;
    this->skMin = p.skMin;
    this->mu = p.mu;
    this->alfa = p.alfa;
    this->d = p.d;
    this->short_Time = p.short_Time;
    this->mid_Time = p.mid_Time;
    this->decimaciones = p.decimaciones;
}

static_Variables::static_Variables(const std::string& opFile) {    
    std::fstream op;
    char *buffer;
    int length;

    op.open(opFile.c_str(), std::ofstream::in);
    if(op)    {	
        op.seekg(0, op.end);
        length = op.tellg();
        op.seekg(0, op.beg);
        buffer = new char[length];
        op.read(buffer, length);
        std::vector<std::string> options;
        try{
            options = split(buffer, "\n");
            // std::cout << options.size() << std::endl;
            if(options.size() == 11){
                this->kMax = atoi(options[0].c_str());
                this->deltaK = atof(options[1].c_str());
                this->kas = this->kMax / this->deltaK;
                this->phi = atof(options[2].c_str());
                this->deltaT = atof(options[3].c_str());
                this->mu = atof(options[4].c_str());
                this->alfa = atof(options[5].c_str());
                this->d = atof(options[6].c_str());
                this->mid_Time = atoi(options[7].c_str());
                this->short_Time = atoi(options[8].c_str());
                this->decimaciones = atoi(options[9].c_str());
            } 
            else{
                std::cout << "Error en el archivo de configuración" << std::endl; 
            }
        }
        catch(int i) {
            std::cout << "Formato del archivo de entrada no es valido" << std::endl;
        }	
        op.close();	
    } 
    else {
        std::cout << "Error al leer el archivo de entrada" << std::endl;
    }	
    std::cout << "kMax = " << this->kMax << std::endl;
    std::cout << "delta_K = " << this->deltaK  << std::endl;
    std::cout << "Número de particiones = " << this->kas << std::endl;
    std::cout << "Fracción de Volumen = "<< this->phi << std::endl;
    std::cout << "Fracción de Tiempo = "<< this->deltaT << std::endl;
    std::cout << "Valor de MU = " << this->mu << std::endl;
    std::cout << "Valor de alpha  = " << this->alfa << std::endl;
    std::cout << "Valor de  d = " << this->d << std::endl;
    std::cout << "Tiempos Medios = "<< this->mid_Time << std::endl;
    std::cout << "Timepos Cortros = "<< this->short_Time << std::endl;
    std::cout << "Número Decimaciones = " << this->decimaciones<< std::endl;
}
/*  Constructor que recibe como parámetro la Fracción de Volumen
 *  desde la línea de comandos
 */
static_Variables::static_Variables(const std::string& opFile, double fracc_vol) {    
    std::fstream op;
    char *buffer;
    int length;

    op.open(opFile.c_str(), std::ofstream::in);
    if(op)    {	
        op.seekg(0, op.end);
        length = op.tellg();
        op.seekg(0, op.beg);
        buffer = new char[length];
        op.read(buffer, length);
        std::vector<std::string> options;
        try{
            options = split(buffer, "\n");
            // std::cout << options.size() << std::endl;
            if(options.size() == 11){
                this->kMax = atoi(options[0].c_str());
                this->deltaK = atof(options[1].c_str());
                this->kas = this->kMax / this->deltaK;
                this->phi = fracc_vol;
                this->deltaT = atof(options[3].c_str());
                this->mu = atof(options[4].c_str());
                this->alfa = atof(options[5].c_str());
                this->d = atof(options[6].c_str());
                this->mid_Time = atoi(options[7].c_str());
                this->short_Time = atoi(options[8].c_str());
                this->decimaciones = atoi(options[9].c_str());
            } 
            else{
                std::cout << "Error en el archivo de configuración" << std::endl; 
            }
        }
        catch(int i) {
            std::cout << "Formato del archivo de entrada no es valido" << std::endl;
        }	
        op.close();	
    } 
    else {
        std::cout << "Error al leer el archivo de entrada" << std::endl;
    }	
    std::cout << "kMax = " << this->kMax << std::endl;
    std::cout << "delta_K = " << this->deltaK  << std::endl;
    std::cout << "Número de particiones = " << this->kas << std::endl;
    std::cout << "Fracción de Volumen = "<< this->phi << std::endl;
    std::cout << "Fracción de Tiempo = "<< this->deltaT << std::endl;
    std::cout << "Valor de MU = " << this->mu << std::endl;
    std::cout << "Valor de alpha  = " << this->alfa << std::endl;
    std::cout << "Valor de  d = " << this->d << std::endl;
    std::cout << "Tiempos Medios = "<< this->mid_Time << std::endl;
    std::cout << "Timepos Cortros = "<< this->short_Time << std::endl;
    std::cout << "Número Decimaciones = " << this->decimaciones<< std::endl;
}


/*
 * Default destructor
 */
static_Variables::~static_Variables() {
}

/*
 * Split the opFile into rows
 */
std::vector<std::string> static_Variables::split(const std::string &text, const std::string & sep) {
  std::vector<std::string> tokens;
  std::size_t start = 0, end = 0;

  while ((end = text.find(sep, start)) != std::string::npos) {
    tokens.push_back(text.substr(start, end - start));
    start = end + 1;
  }
  tokens.push_back(text.substr(start));
  return tokens;
}
/*
* Función que devuelve el número de infinitesimales en la que se va a dividir la función incial
*/
int static_Variables::get_kas(){
    return this->kas;
}