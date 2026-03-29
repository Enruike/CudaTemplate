/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* 
 * File:   file_Management.cpp
 * Author: Aurelio Hernandez
 * Modificación: Andrés Cruz Santaigo
 * Fecha Modificación: December 13, 2017
 * Created on September 26, 2017, 12:40 PM
 */

#include "file_Management.h"

/**
 *  Constructor de la Clase por default
 */ 
file_Management::file_Management() {
}

/**
 * Constructor de la Clase 
 * @param -a_file_name Nombre del Archivo del Factor de Estructura
 */
file_Management::file_Management(const std::string& a_file_name):file_name(a_file_name) {

} 

/**
 * Función que se encarga de guardar el factor de Estructura en un archivo de Texto
 * @param -a_interaction_Potential instancia de la Clase interaction_Potential
 */
void file_Management::save_sk(interaction_Potential *a_interaction_Potential){
    double increment = 0;

    this->out_file.open(this->file_name.c_str());
    if(this->out_file.is_open()){
        for(int i = 0; i < a_interaction_Potential->k_max; i++){
            this->out_file << std::fixed << std::setprecision(8) << increment << "\t";
            this->out_file << std::fixed << std::setprecision(18) <<  a_interaction_Potential->sk[i] << "\n";
            increment += a_interaction_Potential->delta_k;
        }
        this->out_file.clear();
        this->out_file.close();
    }else{
        std::cout << "Error al Crear el Archivo" << std::endl;
    }
}

/**
 * Función que gauarda un valor en notación cientifica (24 cifras significativas) en un 
 * archivo de texto.
 * @param -a_data valor a guardar en el Archivo de texto.
 */
void file_Management::save_data(double a_data){
    if(this->out_file.is_open()){
        // std::cout << "Saving the File..." << std::endl; 
        this->out_file << std::setprecision(24) <<  a_data << std::endl;
    }
}

/**
 * Función que guarda en un Archivo de texto dos valores en notación científica el primer valor
 * con (10 cifras significativas) y el segundo (24 cifras significativas); en una línea separados
 * por tabulación.
 * @param -a_data Primer Valor
 * @param -other_data Segundo Valor
 */
void file_Management::save_data(double a_data, double other_data){
    if(this->out_file.is_open()){
        // std::cout << "Saving the File..." << std::endl; 
        this->out_file << std::setprecision(10) << a_data << "\t";
        this->out_file << std::setprecision(24) << other_data << std::endl;
    }
}

/**
 * Función que crea o abre un archivo de texto, dependiendo del valor de la Bandera
 * @param -True, crea un archivo
 * @param -False, abre un archivo 
 */
void file_Management::openFile(bool first_time){
    if(first_time){
        this->out_file.open(this->file_name.c_str());
    }else{
        this->out_file.open(this->file_name.c_str(), std::ofstream::out | std::ofstream::app);
    }
}

/**
 * Función que se encarga de Cerrar el Archivo
 */ 
void file_Management::closeFile(){
    if(this->out_file.is_open()){
        this->out_file.clear();
        this->out_file.close();
    }
}

/**
 * Constructor por default
 */ 
file_Management::file_Management(const file_Management& orig) {
}

/**
 * Destructor de la Clase
 */ 
file_Management::~file_Management() {
}

