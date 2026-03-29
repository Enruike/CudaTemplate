/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* 
 * File:   dynamic_Module.cpp
 * Author: Daniel Varela
 * Modificación: Andrés Cruz Santiago
 * Fecha Modificaión: December 13, 2017
 * @Instituto de fisica "Manuel Sandoval Vallarta" UASLP
 * Created on September 26, 2017, 12:38 PM
 */

#include "dynamic_Module.h"
#include "file_Management.h"
#include <cuda.h>

#define CUDA_CHECK_RETURN(value) CheckCudaErrorAux(__FILE__,__LINE__, #value, value)

/**
 * Check the return value of the CUDA runtime API call and exit
 * the application if the call has failed.
 */
static void CheckCudaErrorAux (const char *file, unsigned line, const char *statement, cudaError_t err){
	if (err == cudaSuccess)
		return;
	std::cerr << statement<<" returned " << cudaGetErrorString(err) << "("<<err<< ") at "<<file<<":"<<line << std::endl;
	exit (1);
}

/* 
 * Función que se encarga de Calcular la Integrodiferencial del Módulo Dinámico de manera Paralela
 * en la GPU
 */
__global__ void sumTM(int nt, double *delta_z, double *Fself, double *Fcol, double *sk, dynamic_Module data, double *sumDZ, double* arrFself, double* arrFcol, double *etaT){
    int i = threadIdx.x + 1;
    int threadCount = (int)(nt)/2 - 1;

    arrFself[data.mid_Time_dy * blockIdx.x + threadIdx.x] = (delta_z[nt - i] - delta_z[nt - i - 1]) * Fself[i * data.kas_dy + blockIdx.x] + delta_z[i] * (Fself[(nt - i) * data.kas_dy + blockIdx.x] - Fself[(nt - i - 1) * data.kas_dy + blockIdx.x]);
    arrFcol[data.mid_Time_dy * blockIdx.x + threadIdx.x] = (delta_z[nt - i] - delta_z[nt - i - 1]) * Fcol[i * data.kas_dy + blockIdx.x] + delta_z[i] * (Fcol[(nt - i) * data.kas_dy + blockIdx.x] - Fcol[(nt - i - 1) * data.kas_dy + blockIdx.x]);

    __syncthreads();
    if(threadIdx.x == 0){
        int j; 
        double nk = blockIdx.x * data.deltaK_dy, dzN = delta_z[nt-1], lambda, Kcol, Kself;
        double sumFself = 0, sumFcol = 0;
        for(j = 0; j < threadCount; j++){
            sumFself += arrFself[data.mid_Time_dy * blockIdx.x + j];
            sumFcol += arrFcol[data.mid_Time_dy * blockIdx.x + j];
        }
        lambda = 1.0 / (1 + powf(nk /(2 * M_PI * data.alfa_dy), data.mu_dy));
        Kcol = (1.0 / data.deltaT_dy) + (data.d_dy * pow(nk, 2)) / sk[blockIdx.x] + lambda * delta_z[0];
        Kself = (1.0 / data.deltaT_dy) + data.d_dy * pow(nk,2) + lambda * delta_z[0];

        Fself[nt * data.kas_dy + blockIdx.x] =  (1.0 / Kself)
                        * ((lambda * dzN) * (1 - Fself[blockIdx.x])
                        - lambda * delta_z[(int)nt / 2] * Fself[(int)((nt / 2) * data.kas_dy + blockIdx.x)]
                        + lambda * delta_z[nt - 1] * Fself[blockIdx.x]
                        + (1.0 / data.deltaT_dy + lambda * delta_z[0]) * Fself[(int)((nt - 1) * data.kas_dy + blockIdx.x)]
                        - lambda * sumFself);

        Fcol[nt * data.kas_dy + blockIdx.x] = (1.0 / Kcol)
                        * ((lambda * dzN) * (sk[blockIdx.x] - Fcol[blockIdx.x])
                        - lambda * delta_z[(int)nt / 2] * Fcol[(int)((nt / 2) * data.kas_dy + blockIdx.x)]
                        + lambda * delta_z[nt - 1] * Fcol[blockIdx.x]
                        + (1.0 / data.deltaT_dy + lambda * delta_z[0]) * Fcol[(int)((nt - 1) * data.kas_dy + blockIdx.x)]
                        - lambda * sumFcol);
        if(blockIdx.x < data.kas_dy - 1)
            etaT[blockIdx.x] = nk * nk * nk * nk * (sk[blockIdx.x + 1] / sk[blockIdx.x] - 1) * (sk[blockIdx.x + 1] / sk[blockIdx.x] - 1) * (Fcol[nt * data.kas_dy + blockIdx.x] / sk[blockIdx.x]);
        sumDZ[blockIdx.x] = nk * nk * nk * nk * Fself[nt * data.kas_dy + blockIdx.x] * Fcol[nt * data.kas_dy + blockIdx.x] * ((sk[blockIdx.x] - 1.0) / sk[blockIdx.x]) * ((sk[blockIdx.x] - 1.0) / sk[blockIdx.x]);
    }
}

/*
 * Default constructor
 */
dynamic_Module::dynamic_Module() {
    this->kas_dy = 0;
    this->short_Time_dy = 0;
    this->mid_Time_dy = 0;
    this->deltaK_dy = 0;
    this->deltaT_dy = 0;
    this->mu_dy = 0;
    this->d_dy = 0;
    this->alfa_dy = 0;

    this->b = 0;
    this->stat_var = NULL;
    this->ip = NULL;
    this->delta_z = NULL;   
    this->f_col = NULL;
    this->f_self = NULL;
}

/*
 * Parametric constructor, loads input data from opFile
 */
dynamic_Module::dynamic_Module(const std::string& opFile) {
    this->b = 0;
    this->stat_var = new static_Variables(opFile);   

    this->kas_dy = 0;
    this->short_Time_dy = 0;
    this->mid_Time_dy = 0;
    this->deltaK_dy = 0;
    this->deltaT_dy = 0;
    this->mu_dy = 0;
    this->d_dy = 0;
    this->alfa_dy = 0;
    
    this->ip = new interaction_Potential(this->stat_var);
    this->ip->calcula_sk();
    file_Management *a_file_management = new file_Management("sk.dat");//Verificar si se elimina la Instancia
    a_file_management->save_sk(this->ip);
    delete a_file_management;
    this->delta_z = (double*)malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time));   
    this->f_col = (double*)malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas);
    this->f_self = (double*)malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas);
}

/*
 *   Constructor de la Clase 
 *   @param -opFile Nombre del Archivo con los valores de Entrada 
 *   @param -fracc_vol Fracción de Volumen
 */
dynamic_Module::dynamic_Module(const std::string& opFile, double fracc_vol) {
    this->b = 0;
    this->stat_var = new static_Variables(opFile, fracc_vol);   

    this->kas_dy = 0;
    this->short_Time_dy = 0;
    this->mid_Time_dy = 0;
    this->deltaK_dy = 0;
    this->deltaT_dy = 0;
    this->mu_dy = 0;
    this->d_dy = 0;
    this->alfa_dy = 0;
    
    this->ip = new interaction_Potential(this->stat_var);
    this->ip->calcula_sk();
    file_Management *a_file_management = new file_Management("sk.dat");//Verificar si se elimina la Instancia
    a_file_management->save_sk(this->ip);
    delete a_file_management;
    this->delta_z = (double*)malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time));   
    this->f_col = (double*)malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas);
    this->f_self = (double*)malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas);
}

/*
 *  Default destructor
 */
dynamic_Module::~dynamic_Module() {
    delete this->stat_var;
    delete this->ip;    
    free(this->f_col);
    free(this->f_self);
    free(this->delta_z);
}

dynamic_Module::dynamic_Module(const DynamicParams& p) : dynamic_Module() {
    this->b = 0;
    this->stat_var = new static_Variables(p);

    this->ip = new interaction_Potential(this->stat_var);
    this->ip->calcula_sk();

    file_Management *a_file_management = new file_Management("sk.dat");
    a_file_management->save_sk(this->ip);
    delete a_file_management;

    this->delta_z = (double*) malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time));
    this->f_col   = (double*) malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas);
    this->f_self  = (double*) malloc(sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas);

    this->mid_Time_dy   = this->stat_var->mid_Time;
    this->short_Time_dy = this->stat_var->short_Time;
    this->kas_dy        = this->stat_var->kas;
    this->deltaK_dy     = this->stat_var->deltaK;
    this->deltaT_dy     = this->stat_var->deltaT;
    this->mu_dy         = this->stat_var->mu;
    this->d_dy          = this->stat_var->d;
    this->alfa_dy       = this->stat_var->alfa;
}

/**
 * Función para Calcular los Tiempos Cortos
 */
void dynamic_Module::short_Time_Dynamic() {
    int  ti, nk;
    double suma, k, i;
    std::cout << "Inicio de tiempos cortos" << std::endl;

    for(i = this->stat_var->deltaT, ti = 0; ti < this->stat_var->short_Time; i += this->stat_var->deltaT, ti++) {
        suma = 0;
        for(k = 0, nk = 0; k < this->stat_var->kMax; k += this->stat_var->deltaK, nk++) {
            this->f_self[nk + (ti * this->stat_var->kas)] = exp(-this->stat_var->d * k * k * i);
            this->f_col[nk + (ti * this->stat_var->kas)] = exp((-this->stat_var->d * k * k * i) / ip->sk[nk]) * ip->sk[nk];
            std::cout << std::setprecision(20) << exp((-this->stat_var->d * k * k * i) / ip->sk[nk])  << std::endl;
            //if(k > 1)
               // exit(1);
            suma += k * k *k * k * this->f_self[nk + (ti * this->stat_var->kas)] * this->f_col[nk + (ti * this->stat_var->kas)] * (((ip->sk[nk]-1.0) / ip->sk[nk] ) * ((ip->sk[nk]-1.0) / ip->sk[nk]) );
        }
        this->delta_z[ti] = (suma * this->stat_var->deltaK * this->stat_var->d) / (36 * M_PI * (this->stat_var->phi));
        std::cout << std::setprecision(20) << this->delta_z[ti] << std::endl;
    }
    std::cout << "Fin de los tiempos cortos" << std::endl;
   // exit(1);
}

/**
 * Función Paralela para Calcular la Integral de la Ecuación Generalizada de Langevin
 */
void dynamic_Module::mid_Time_Dynamic(int a_initial_time, int a_final_time) {
    int nt, i, j;
    double *fself, *fcol, *sumDZ, *etaT; 
    double *d_sumDZ, *d_fself, *d_fcol, *d_deltaZ, *d_sk, *d_etaT, *d_arrFself, *d_arrFcol;
    double dZN, sum, sumEta, dzaprox;
    double error, ERROR;
    int count_kernel_calls = 0;
    dynamic_Module data_aux;

    data_aux.mid_Time_dy = stat_var->mid_Time;
    data_aux.short_Time_dy = stat_var->short_Time;
    data_aux.kas_dy = stat_var->kas;
    data_aux.deltaK_dy = stat_var->deltaK;
    data_aux.deltaT_dy = stat_var->deltaT;
    data_aux.mu_dy = stat_var->mu;
    data_aux.d_dy = stat_var->d;
    data_aux.alfa_dy = stat_var->alfa;  

    cudaSetDevice(0);
    ERROR = 0.0001;
    fself = this->f_self;
    fcol = this->f_col;
    sumDZ = (double*) malloc(sizeof(double) * this->stat_var->kas);
    etaT = (double*) malloc(sizeof(double) * this->stat_var->kas);
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_deltaZ, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time)));
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_sk, sizeof(double) * this->stat_var->kas));
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_fself, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas));
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_fcol, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas));
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_sumDZ, sizeof(double) * this->stat_var->kas));    
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_etaT, sizeof(double) * this->stat_var->kas));
    CUDA_CHECK_RETURN(cudaMemcpy(d_fself, fself, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas, cudaMemcpyHostToDevice));    
    CUDA_CHECK_RETURN(cudaMemcpy(d_fcol, fcol, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas, cudaMemcpyHostToDevice));
    CUDA_CHECK_RETURN(cudaMemcpy(d_sk, this->ip->sk, sizeof(double) * this->stat_var->kas, cudaMemcpyHostToDevice));
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_arrFself, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas));
    CUDA_CHECK_RETURN(cudaMalloc((void**) &d_arrFcol, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas));
    CUDA_CHECK_RETURN(cudaMemcpy(d_deltaZ, this->delta_z, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time), cudaMemcpyHostToDevice));
    
    for(nt = a_initial_time; nt < a_final_time; nt ++){
        i = (int) (nt / 2 - 1);
        dZN = this->delta_z[nt - 1];
        do{
            sum = 0;
            sumEta = 0;
            // std::cout << "Ejecución del Kernel" << std::endl;
            sumTM <<<this->stat_var->kas, i>>> (nt, d_deltaZ, d_fself, d_fcol, d_sk, data_aux, d_sumDZ, d_arrFself, d_arrFcol, d_etaT);            
            count_kernel_calls++;
            // std::cout << "Numero de llamadas al Kernel = " << count_kernel_calls << std::endl;
            CUDA_CHECK_RETURN(cudaMemcpy(fself, d_fself, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas, cudaMemcpyDeviceToHost));
            // std::cout << "Finalizacioón del Kernel" << std::endl;
            CUDA_CHECK_RETURN(cudaMemcpy(sumDZ, d_sumDZ, (sizeof(double) * this->stat_var->kas), cudaMemcpyDeviceToHost));
            CUDA_CHECK_RETURN(cudaMemcpy(etaT, d_etaT, (sizeof(double) * this->stat_var->kas), cudaMemcpyDeviceToHost));
            for(j = 0; j < this->stat_var->kas; j ++){
                sum += sumDZ[j];
                sumEta += etaT[j];
            }    
            dzaprox = (this->stat_var->d * sum * this->stat_var->deltaK) / (36 * this->stat_var->phi * M_PI);
            error = fabs(dzaprox - dZN) / dzaprox;
            dZN = dzaprox;
        }while(error > ERROR);
        this->delta_z[nt] = dZN;
        CUDA_CHECK_RETURN(cudaMemcpy(d_deltaZ + nt, &this->delta_z[nt], sizeof(double), cudaMemcpyHostToDevice));
    }
    CUDA_CHECK_RETURN(cudaMemcpy(fself, d_fself, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas, cudaMemcpyDeviceToHost));
    CUDA_CHECK_RETURN(cudaMemcpy(fcol, d_fcol, sizeof(double) * (this->stat_var->mid_Time + this->stat_var->short_Time) * this->stat_var->kas, cudaMemcpyDeviceToHost));

    cudaFree(d_deltaZ);
    cudaFree(d_sk);
    cudaFree(d_fself);
    cudaFree(d_fcol);
    cudaFree(d_sumDZ);
    cudaFree(d_etaT);
    cudaFree(d_arrFself);
    cudaFree(d_arrFcol);
    free(sumDZ);
    free(etaT);
}

/**
 * Función para Calcular los Tiempos Largos del Módulo Dinámico
 */
void dynamic_Module::long_Time_Dynamic() { 
    std::cout << "Inician los Tiempos Largos" << std::endl;
    int i, nt, k, x;
    double t = 0.0000001;
    file_Management *file_delta_z = new file_Management("delta_z.dat");
    file_Management *file_coeficiente = new file_Management("coeficiente.dat");
    file_Management *file_fself = new file_Management("fself.dat");
    file_Management *file_fcol = new file_Management("fcol.dat");
    //file_Management *file_msd = new file_Management("msd.dat");
    double delta_tiempo = this->stat_var->deltaT;

    file_delta_z->openFile(true);
    file_delta_z->closeFile();
    file_delta_z->openFile(false);

    file_fself->openFile(true);
    file_fcol->openFile(true);
    x = (int) ((exp(1)) / this->stat_var->deltaK);
    for(int j = 0; j < this->stat_var->mid_Time; j++, t += this->stat_var->deltaT){
        this->b += this->delta_z[j] * this->stat_var->deltaT; 
        file_delta_z->save_data(this->delta_z[j]);
        file_fself->save_data(this->f_self[ x + j * this->stat_var->kas]);
        file_fcol->save_data(this->f_col[x + j * this->stat_var->kas]);

        std::cout << std::setprecision(20) << this->delta_z[j]<< std::endl;
        //if(j > 10){
        //    exit(1);
        //}
    }
    for(i = 0; i < this->stat_var->decimaciones; i++){
        // std::cout << "Número de Decimaciones = " << i << std::endl;
        this->stat_var->deltaT = this->stat_var->deltaT * 2;
        for(nt = 0; nt < (int)(this->stat_var->mid_Time) / 2; nt++){
            for(k = 0; k < this->stat_var->kas; k++){
                this->f_col[k + (nt * this->stat_var->kas)] = this->f_col[k + (nt * 2 + 1) * this->stat_var->kas];
                this->f_self[k + (nt * this->stat_var->kas)] = this->f_self[k + (nt *2 + 1) * this->stat_var->kas];
            }
            this->delta_z[nt] = this->delta_z[nt * 2 + 1];
        }
        // std::cout << "Valor de Tiempos Mediossss = " << this->stat_var->mid_Time << std::endl;
        mid_Time_Dynamic((int) this->stat_var->mid_Time / 2, this->stat_var->mid_Time);
        for(int j = (int) this->stat_var->mid_Time / 2; j < this->stat_var->mid_Time; j++, delta_tiempo = delta_tiempo + this->stat_var->deltaT, t = t + this->stat_var->deltaT){
            this->b += this->delta_z[j] * this->stat_var->deltaT;           
            file_delta_z->save_data(this->delta_z[j]);
            file_fself->save_data(this->f_self[x + j * this->stat_var->kas]);
            file_fcol->save_data(this->f_col[x + j * this->stat_var->kas]);    
        }
    }   
    file_delta_z->closeFile();
    file_fself->closeFile();
    file_fcol->closeFile();
    file_coeficiente->openFile(true);
    this->b = 1 / (1 + this->b);
    std::cout << "Coeficiente de difusión: " << this->b<< std::endl;
    file_coeficiente->save_data(this->b);
    file_coeficiente->closeFile();
}