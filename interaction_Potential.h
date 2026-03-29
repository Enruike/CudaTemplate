/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* 
 * File:   interaction_Potential.h
 * Author: Aurelio Hernandez
 *
 * Created on September 26, 2017, 12:39 PM
 */

#ifndef INTERACTION_POTENTIAL_H
#define INTERACTION_POTENTIAL_H

#include "static_Variables.h"
#include <cmath>
#include <iomanip>

class interaction_Potential {
public:
    friend class file_Management;
    friend class dynamic_Module;
    interaction_Potential();
    interaction_Potential(static_Variables *a_static_variables);
    interaction_Potential(const interaction_Potential& orig);
    virtual ~interaction_Potential();
    void calcula_sk();
public:   
    double k_cero();
    double p_cero(double a_k);
    double p_uno(double a_k);
    double p_dos(double a_k);
    double sk_i(double a_k);   
    double *sk;
    double k_max;
    double delta_k;
    double phi;
    double phi_correction;
    double sk_max;
    double sk_min;
    int max_position;
};

#endif /* INTERACTION_POTENTIAL_H */

