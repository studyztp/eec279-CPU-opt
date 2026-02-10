#include <iostream>
#include <math.h>

// function to add the elements of two arrays
__global__
void add(int n, float *x, float *y)
{
//   for (int i = 0; i < n; i++)
//       y[i] = x[i] + y[i];
  int index = blockIdx.x * blockDim.x + threadIdx.x;
  int stride = blockDim.x * gridDim.x;
  for (int i = index; i < n; i += stride)
    y[i] = x[i] + y[i];
}

int main(void)
{
  int N = 1<<20; // 1M elements

  float *x, *y;

  cudaMallocManaged(&x, N*sizeof(float));
  cudaMallocManaged(&y, N*sizeof(float));

  int blockSize = 256;
  int numBlocks = (N + blockSize - 1) / blockSize;
  
  cudaEvent_t start, stop;
  cudaEventCreate(&start);
  cudaEventCreate(&stop);

  for (int numThreads=1; numThreads<blockSize+1;numThreads++) {
    for (int i = 0; i < N; i++) {
        x[i] = 1.0f;
        y[i] = 2.0f;
    }
    cudaEventRecord(start);
    add<<<numBlocks, numThreads>>>(N, x, y);
    cudaEventRecord(stop);
    // cudaDeviceSynchronize();
    cudaEventSynchronize(stop);
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    float maxError = 0.0f;
    for (int i = 0; i < N; i++)
        maxError = fmax(maxError, fabs(y[i]-3.0f));
    std::cout << "Max error: " << maxError << std::endl;
    printf("thread: %i, blocks: %i \n", numThreads, numBlocks);
    printf("Bandwidth (GB/s): %f \n", N*4*3/milliseconds/pow(10,6));

  }

  cudaFree(x);
  cudaFree(y);
  cudaEventDestroy(start);
  cudaEventDestroy(stop);

  return 0;
}