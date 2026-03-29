/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* 
 * File: dynamic_Module.h
 * Author: Daniel Varela
 * Modificación: Andrés Cruz Santiago
 * Fecha Modificaión: December 13, 2017
 * @Instituto de fisica "Manuel Sandoval Vallarta" UASLP
 * Created on September 26, 2017, 12:38 PM
 */

#ifndef DYNAMIC_MODULE_H
#define DYNAMIC_MODULE_H

#include "static_Variables.h"
#include "interaction_Potential.h"
#include <string>
#include <iostream>
#include <math.h>

class dynamic_Module {
public:
    dynamic_Module();
    dynamic_Module(const std::string& opFile);
    dynamic_Module(const std::string& opFile, double fracc_vol);
    dynamic_Module(const DynamicParams& p);
    virtual ~dynamic_Module();
    void short_Time_Dynamic();
    void mid_Time_Dynamic(int a_initial_time, int a_final_time);
    void long_Time_Dynamic();
public:
    static_Variables *stat_var;
    interaction_Potential *ip;    
    double *f_self;
    double *f_col;
    double *delta_z;
    double b;
public:
    int mid_Time_dy;
    int short_Time_dy;
    int kas_dy;
    double deltaK_dy;
    double deltaT_dy;
    double mu_dy;
    double d_dy;
    double alfa_dy;
};

#endif /* DYNAMIC_MODULE_H */

