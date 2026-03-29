/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* 
 * File:   interaction_Potential.cpp
 * Author: Aurelio Hernandez
 * Modificación: Andrés Cruz Santaigo
 * Fecha Modificación: December 13, 2017 
 * Created on September 26, 2017, 12:39 PM
 */

#include "interaction_Potential.h"

/**
 * Constructor por default
 */
interaction_Potential::interaction_Potential() {}

/**
 *  Constructor que recibe cómo parámetro una instancia de la Clase
 *  static_Variables, reserva memoria para el Factor de Estructura del
 *  Potencial de Intereacción(Esfera Dura).
 */ 
interaction_Potential::interaction_Potential(static_Variables *a_static_variables) {
    this->sk = (double*) malloc(sizeof(double) * a_static_variables->kas);        
    this->k_max = a_static_variables->kas;
    this->delta_k = a_static_variables->deltaK;
    this->phi = a_static_variables->phi;
    this->phi_correction = this->phi - (this->phi * this->phi) / 16.0;
    this->sk_max = a_static_variables->skMax;
    this->sk_min = a_static_variables->skMin;
    this->max_position = 0;
}

/**
 * Constructor de la Clase por default 
 */
interaction_Potential::interaction_Potential(const interaction_Potential& orig) {}

/**
 *  Destructor de la Calse
 *  Libera la memoria reservada del Factor de Estuctura 
 */
interaction_Potential::~interaction_Potential() {
    free(sk);
}

/** Función para calcular el Factor de Estructura Estático para Esferea Dura [S(k=0)]
 *  return -sk Factor de Estructura Estático (k=0)
 **/
double interaction_Potential::k_cero(){
    double ck, sk;

    // std::cout <<  std::setprecision(10) << "Valor de Phiiiii = " << this->phi_correction << std::endl;
	ck = this->phi_correction * (this->phi_correction * this->phi_correction * this->phi_correction - 4 * this->phi_correction * this->phi_correction + 2 * this->phi_correction - 8) / pow(1 - this->phi_correction, 4); //Función de Correlación Directa
	sk = 1 / (1.0 - ck);
	return sk;
}

/**
 * Función para Calcular el Polinomio Cero
 * @param -k Número de Onda
 * return -res Valor del Polinomio Cero
 */
double interaction_Potential::p_cero(double a_k){
    double res;

    res = 3 * this->phi_correction * (pow(a_k, 2) * pow(2 + this->phi_correction, 2) + 4 * pow(1 + 2 * this->phi_correction, 2));
    return res;
}

/**
 * Función para Calcular el Polinomio Uno
 * @param -k Número de Onda
 * return -res Valor del Polinomio Uno
 **/
double interaction_Potential::p_uno(double a_k){
    double res;

	res = -12 * this->phi_correction * pow(1 + 2 * this->phi_correction, 2) + a_k * a_k * (1 - 6 * this->phi_correction + 5 * pow(this->phi_correction, 3));
	return res;
}

/**
 * Función para Calcular el Polinomio Dos
 * @param -k Número de Onda
 * return -res Valor del Polinomio Dos
 **/
double interaction_Potential::p_dos(double a_k){
    double res;

    res = -12 * this->phi_correction* pow(1 + 2 * this->phi_correction, 2)
			+ 3 * this->phi_correction * a_k * a_k * (-2 + 4 * this->phi_correction + 7 * this->phi_correction * this->phi_correction)
			- (pow(a_k, 4) / 2.0) * (2 - 3 * this->phi_correction + pow(this->phi_correction, 3));
	return res;
}

/**
 * Función para calcular el Factor de Estructura Estático para Esfera Dura
 * @param -a_k Número de Onda (k != 0)
 * return -sk Factor de Estructura Estático
 */
double interaction_Potential::sk_i(double a_k){
    double sk, ck;

	a_k = a_k * pow((this->phi - (this->phi * this->phi) / 16.0) / this->phi, 1 / 3.0);
	ck = (-24.0 * this->phi_correction / (pow(a_k, 6) * pow(1 - this->phi_correction, 4))) * (this->p_cero(a_k) + this->p_uno(a_k) * a_k * sin(a_k) + this->p_dos(a_k) * cos(a_k));
	sk = 1 / (1 - ck);
	return sk;
}

/*
 * Función para calcular el Factor de Estructura Estático para Esfera Dura,
 * también optiene el valor máximo del Factor de Estructura Estático para
 * Esfera Dura
 */
void interaction_Potential::calcula_sk(){
    double sk_max_aux, increment = this->delta_k;
    int posicionMax;

    sk_max_aux = this->sk_min = this->sk[0] = this->k_cero();
    for(int i = 1; i < this->k_max; i++){
        this->sk[i] = this->sk_i(increment);
        if(this->sk[i] > sk_max_aux){
            this->max_position = i; 
            sk_max_aux = this->sk[i];
        }
        increment += this->delta_k;
    }
    this->sk_max = sk_max_aux;
    std::cout << "Skmax = " << this->sk_max << ", " << this->max_position << std::endl;
    // Imprime valores de HS_SK
    // for(int i = 0; i < this->k_max; i++){
    //     std::cout << this->sk[i] << std::endl;
    // }
    // std::cout << "Valor Máximo de S(k) = " << this->sk_max << std::endl;
}