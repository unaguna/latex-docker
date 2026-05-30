# texliveの公式イメージを使う
FROM texlive/texlive:latest

# ユーザーの追加（公式イメージではtexliveというユーザーがある）
ARG USERNAME=texlive

# ユーザー切り替え
USER $USERNAME

COPY bashrc_suffix /home/$USERNAME/bashrc_suffix
RUN cat /home/$USERNAME/bashrc_suffix >> /home/$USERNAME/.bashrc
RUN rm /home/$USERNAME/bashrc_suffix
