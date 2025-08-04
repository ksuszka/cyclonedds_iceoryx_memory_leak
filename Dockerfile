FROM ros:humble

# Fix expired ROS GPG key issue
RUN apt-get update || true
RUN apt-get install -y curl gnupg2
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.asc | gpg --dearmor -o /usr/share/keyrings/ros-archive-keyring.gpg
RUN rm -f /etc/apt/sources.list.d/ros2-latest.list
RUN echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/ros2.list > /dev/null

RUN apt-get update && apt-get install -y \
    lsb-release \
    build-essential \
    python3-colcon-common-extensions

RUN apt-get update && apt-get install -y \
    ros-$ROS_DISTRO-rmw-cyclonedds-cpp
RUN mkdir -p /ws

RUN apt-get update && apt-get upgrade -y

ENV RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
ENV CYCLONEDDS_URI='<Domain id="any"><SharedMemory><Enable>true</></></>'
WORKDIR /ws
COPY . /ws/src

RUN . /opt/ros/$ROS_DISTRO/setup.sh \
    && colcon build

RUN echo "source /ws/install/setup.bash" >> /root/.bashrc
