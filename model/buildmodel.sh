#!/bin/bash

ollama create strontiumagent -f ./Modelfile.strontium

ollama create cmdchecker -f ./Modelfile.cmdchecker