import ssl
ssl._create_default_https_context = ssl._create_unverified_context

import torch
import torchvision
import coremltools as ct
import urllib.request
import json

url = "https://raw.githubusercontent.com/anishathalye/imagenet-simple-labels/master/imagenet-simple-labels.json"
with urllib.request.urlopen(url) as response:
    labels = json.loads(response.read().decode())

model = torchvision.models.mobilenet_v2(weights='IMAGENET1K_V1')
model.eval()

traced = torch.jit.trace(model, torch.rand(1, 3, 224, 224))

mlmodel = ct.convert(
    traced,
    inputs=[ct.ImageType(name="image", shape=(1, 3, 224, 224), scale=1/255.0)],
    classifier_config=ct.ClassifierConfig(class_labels=labels),
    convert_to="neuralnetwork"
)

mlmodel.save("MyAwesomeModel.mlmodel")
