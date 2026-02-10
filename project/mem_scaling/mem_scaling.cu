#include <iostream>
#include <fstream>
#include <cstdlib>
#include <nvml.h>
__global__ 
void gpu_bw(int* arr, int* res, int* clk, int arr_size) {
    
    int index = blockIdx.x * blockDim.x + threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    uint32_t start = 0, stop = 0;
    for(int i = index; i < arr_size; i += stride) {
        res[i] = arr[i];
    }
    __syncthreads();
    asm volatile ("mov.u32 %0, %%clock;" : "=r"(start) :: "memory");
    for(int i = index; i < arr_size; i += stride) {
        res[i] = arr[i];
    }
    __syncthreads();
    asm volatile ("mov.u32 %0, %%clock;" : "=r"(stop) :: "memory");
    clk[index] = (((int)(stop-start)));
}

int main(int argc, char const *argv[]) {
    int test_size = 1<<21; //2M elements
    int blocks = 1;
    int maxBlock = 48;
    int threads = 256;
    int *clk, *res, *arr;
    std::ofstream file;
    std::string filename = "scale_data.csv";
    for(int ari = 1; ari < argc; ari++) {
        if(!strcmp(argv[ari],"-b")) {
            if (ari < argc) {
                maxBlock = atoi(argv[++ari]);
            } else {
                std::cout << "please pass in maximun block number \n";
                exit(-1);
            }
        } else if (!strcmp(argv[ari],"-t")) {
            if (ari < argc) {
                threads = atoi(argv[++ari]);
            } else {
                std::cout << "please pass in thread number \n";
                exit(-1);
            }
        } else if (!strcmp(argv[ari],"-m")) {
            if (ari < argc) {
                test_size = atoi(argv[++ari]);
            } else {
                std::cout << "please pass in test size in bytes\n";
                exit(-1);
            }
        } else if (!strcmp(argv[ari],"-n")) {
            if (ari < argc) {
                filename = argv[++ari];
                filename += ".csv";
            } else {
                std::cout << "please pass in number of iterations\n";
                exit(-1);
            }
        } else if (!strcmp(argv[ari], "-h")) {
            std::cout << "[-b #] can setup maximun number of blocks (default 48)\n" <<
                        "[-t #] can setup number of threads (default 1)\n" <<
                        "[-m #] can setup test memory size (default 2MB)\n" <<
                        "[-n #] can setup output filename (default as " <<
                        "scale_data)\n" << std::endl;
            exit(-1);
        } else {
            std::cout << argv[ari] << " is not vaild \n";
            std::cout << "[-b #] can setup maximun number of blocks (default 48)\n" <<
                        "[-t #] can setup number of threads (default 1)\n" <<
                        "[-m #] can setup test memory size (default 2MB)\n" <<
                        "[-n #] can setup output filename (default as " <<
                        "scale_data)\n" <<std::endl;
            exit(-1);
        }
    }
    int arr_size = test_size/sizeof(int)/2;
    int* check = new int [arr_size];
    file.open(filename);
    file << "blocks" <<", " << "BW" << ", " << "time" <<std::endl;
    cudaError err;
    cudaMallocManaged(&arr, arr_size*sizeof(int));
    cudaMallocManaged(&res, arr_size*sizeof(int));
    cudaMallocManaged(&clk, threads*maxBlock*sizeof(int));
    for(int i = 0; i < arr_size; i ++) {
        arr[i] = i;
        check[i] = i;
    }
    gpu_bw<<<blocks,threads>>>(arr,res,clk,arr_size);
    float time = 0;
    float bw = 0;
    for(blocks = 1; blocks <= maxBlock; blocks++) {
        gpu_bw<<<blocks,threads>>>(arr,res,clk,arr_size);
        cudaDeviceSynchronize();
        time = 0;
        gpu_bw<<<blocks,threads>>>(arr,res,clk,arr_size);
        cudaDeviceSynchronize();
        err = cudaGetLastError();
        if (err != cudaSuccess) {
            printf("error: %s\n", cudaGetErrorString(err));
            file.close();
            exit(-1);
        }
        for(int z = 0; z < arr_size; z ++) {
            if(check[z]!= res[z])
                printf("not matched\n");
        }
        for(int z = 0; z < blocks*threads; z ++) {
            time += clk[z];
        }
        time= (1/(1365*pow(10,6)))*time/threads/blocks;
        bw = (test_size*2)/time/pow(10,9);
        file << blocks << ", " << bw << ", " << time << std::endl;
        time = 0;
    }
    delete [] check;
    file.close();

    return 0;
}