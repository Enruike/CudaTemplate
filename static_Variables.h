#ifndef STATIC_VARIABLES_H
#define STATIC_VARIABLES_H

#include <iostream>
#include <string>
#include <vector>
#include <cstdlib>
#include <fstream>

struct DynamicParams {
    int kMax = 40;
    double deltaK = 0.2;
    double phi = 0.582;
    double deltaT = 1e-7;
    double skMax = 0.0;
    double skMin = 0.0;
    double mu = 2.0;
    double alfa = 1.305;
    double d = 1.0;
    int short_Time = 10;
    int mid_Time = 1000;
    int decimaciones = 30;
};

class static_Variables {
    friend class dynamic_Module;
    friend class interaction_Potential;

public:
    static_Variables();
    static_Variables(const std::string &opFile);
    static_Variables(const std::string &opFile, double fracc_vol);
    static_Variables(const DynamicParams& p);
    virtual ~static_Variables();

    std::vector<std::string> split(const std::string &text, const std::string & sep);
    int get_kas();

private:
    int kMax;
    int kas;
    double deltaK;
    double phi;
    double deltaT;
    double skMax;
    double skMin;
    double mu;
    double alfa;
    double d;
    int short_Time;
    int mid_Time;
    int decimaciones;
};

#endif