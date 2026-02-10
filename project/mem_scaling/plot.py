import pandas as pd
import math
import matplotlib.pyplot as matplt
import numpy as np
    
data = pd.read_csv("/home/studyztp/eec279/project/mem_scaling/scale_data.csv",skipinitialspace=True)
matplt.figure(figsize=(18,6.66))
matplt.plot(data["blocks"], data['BW'], color="g",label="RTX2060 L2 Bandwidth, 2MB test size")
matplt.grid(visible=True, which='major')
matplt.xlabel('Block Count')
matplt.legend(loc='upper left')
matplt.xticks(range(1,49))
matplt.ylabel('Bandwidth(GB/s)')
matplt.title("RTX2060 Shared Cache Bandwidth Scaling, Local Size = 256")
matplt.savefig("shared_cache_bw.png")