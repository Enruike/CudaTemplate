#include <pybind11/pybind11.h>
#include <pybind11/stl.h>
#include "dynamic_Module.h"

namespace py = pybind11;

PYBIND11_MODULE(dynamic_module, m) {
    m.doc() = "Python bindings for the legacy dynamic_Module CUDA/C++ engine";

    py::class_<DynamicParams>(m, "DynamicParams")
        .def(py::init<>())
        .def_readwrite("kMax", &DynamicParams::kMax)
        .def_readwrite("deltaK", &DynamicParams::deltaK)
        .def_readwrite("phi", &DynamicParams::phi)
        .def_readwrite("deltaT", &DynamicParams::deltaT)
        .def_readwrite("skMax", &DynamicParams::skMax)
        .def_readwrite("skMin", &DynamicParams::skMin)
        .def_readwrite("mu", &DynamicParams::mu)
        .def_readwrite("alfa", &DynamicParams::alfa)
        .def_readwrite("d", &DynamicParams::d)
        .def_readwrite("short_Time", &DynamicParams::short_Time)
        .def_readwrite("mid_Time", &DynamicParams::mid_Time)
        .def_readwrite("decimaciones", &DynamicParams::decimaciones);

    py::class_<dynamic_Module>(m, "DynamicModule")
        .def(py::init<const DynamicParams&>())
        .def(py::init<const std::string&>(), py::arg("options_file"))
        .def(py::init<const std::string&, double>(), py::arg("options_file"), py::arg("volume_fraction"))
        .def("short_time", &dynamic_Module::short_Time_Dynamic)
        .def("mid_time", &dynamic_Module::mid_Time_Dynamic,
             py::arg("initial_time"), py::arg("final_time"))
        .def("long_time", &dynamic_Module::long_Time_Dynamic);
}