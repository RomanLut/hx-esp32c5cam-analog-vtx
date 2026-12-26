"""Stops the build unless it runs with core 6.2 of PlatformIO. platformio.ini starts it.

The platform and the core each bring their own SCons, and a build fails when these differ. Platform 55.03.312-1 has the
SCons of core 6.2. Another core may bring another one, so change CORE only together with the platform.
"""
import sys

from platformio import VERSION, __version__

CORE = (6, 2)
COMMAND = 'uvx --python 3.11 --from pioarduino==6.2.2 pio run'

if tuple(VERSION[:2]) != CORE:
    sys.exit(f'This project needs PlatformIO Core {CORE[0]}.{CORE[1]}, but this is {__version__}. Build with: {COMMAND}')
