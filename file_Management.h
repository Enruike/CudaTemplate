/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/* 
 * File:   file_Management.h
 * Author: Aurelio Hernandez
 * Modificación: Andrés Cruz Santiago
 * Fecha Modificación: December 13, 2017
 * Created on September 26, 2017, 12:40 PM
 */

#ifndef FILE_MANAGEMENT_H
#define FILE_MANAGEMENT_H

#include <fstream>
#include <string>
#include <iomanip>
#include "interaction_Potential.h"

class file_Management {
public:
    file_Management();
    file_Management(const file_Management& orig);
    file_Management(const std::string& a_file_name);
    virtual ~file_Management();
    void save_sk(interaction_Potential *a_interaction_potential);
    void save_delta_z(bool first_time);
    void openFile(bool first_time);
    void save_data(double a_data);
    void save_data(double a_data, double other_data);
    void closeFile();
private:
    std::string file_name;
    std::ofstream out_file;
};

#endif /* FILE_MANAGEMENT_H */

