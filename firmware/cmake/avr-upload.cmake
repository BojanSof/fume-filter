set(AVR_PROGRAMMER usbasp CACHE STRING "AVRDUDE programmer ID")
set(AVR_PORT usb CACHE STRING "AVRDUDE port")
set(AVR_BAUD "" CACHE STRING "Serial programmer baud")
set(AVR_ISP_PERIOD "10" CACHE STRING "ISP bit clock period in microseconds; empty omits -B")

set(programmer_args -p t45 -c "${AVR_PROGRAMMER}")
if(NOT AVR_PORT STREQUAL "")
    list(APPEND programmer_args -P "${AVR_PORT}")
endif()
if(NOT AVR_BAUD STREQUAL "")
    list(APPEND programmer_args -b "${AVR_BAUD}")
endif()
if(NOT AVR_ISP_PERIOD STREQUAL "")
    list(APPEND programmer_args -B "${AVR_ISP_PERIOD}")
endif()

if(AVRDUDE)
    add_custom_target(flash
        COMMAND "${AVRDUDE}" ${programmer_args} -U "flash:w:${hex}:i"
        DEPENDS firmware USES_TERMINAL VERBATIM)
    add_custom_target(verify
        COMMAND "${AVRDUDE}" ${programmer_args} -U "flash:v:${hex}:i"
        DEPENDS firmware USES_TERMINAL VERBATIM)
    add_custom_target(read-fuses
        COMMAND "${AVRDUDE}" ${programmer_args} -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h
        USES_TERMINAL VERBATIM)
    add_custom_target(program-fuses
        COMMAND "${AVRDUDE}" ${programmer_args} -U lfuse:w:0x62:m -U hfuse:w:0xDC:m -U efuse:w:0xFF:m
        USES_TERMINAL VERBATIM)
else()
    foreach(target flash verify read-fuses program-fuses)
        add_custom_target(${target}
            COMMAND "${CMAKE_COMMAND}" -E echo "Install avrdude or set AVRDUDE, then reconfigure."
            COMMAND "${CMAKE_COMMAND}" -E false VERBATIM)
    endforeach()
endif()
