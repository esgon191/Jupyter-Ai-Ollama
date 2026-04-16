#!/bin/zsh
docker run -p 8888:8888 -v $(pwd):/home/jupyter/notebooks jupyter-ai
